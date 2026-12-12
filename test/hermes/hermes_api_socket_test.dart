import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/hermes/api/hermes_api.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/hermes_failure.dart';

import '../support/fixtures.dart';
import 'support/api_harness.dart';
import 'support/loopback_gateway.dart';

/// [HermesApi] over the socket: the roster, sessions, turns and
/// background work.
void main() {
  setUpApi(connect: true);

  Map<String, dynamic> sent(String method) =>
      gateway.calls.lastWhere((c) => c.method == method).params;

  test('the roster: bots, avatars, the Bot Chat by title', () async {
    gateway.rpc['profiles.list'] = (_) => const RpcResult({
      'profiles': [
        {'name': 'nova'},
        {'name': ''},
        'junk',
      ],
    });
    gateway.rpc['profiles.get_asset'] = (p) => RpcResult(
      p['name'] == 'nova'
          ? {'found': true, 'data': 'data:image/png;base64,AA'}
          : {'found': false},
    );
    gateway.rpc['session.list'] = (_) => const RpcResult({
      'sessions': [
        {'id': 'a1', 'title': 'Bot Chat', 'message_count': 3},
      ],
    });

    expect((await api.listProfiles()).map((p) => p.name), ['nova']);
    expect(sent('profiles.list'), {'include_sessions': true});
    expect(await api.profileAvatar('nova'), startsWith('data:image/png'));
    expect(await api.profileAvatar('none'), isNull);
    final chat = await api.findByTitle('nova', 'Bot Chat');
    expect((chat?.id, chat?.profile), ('a1', 'nova'));
    expect(sent('session.list'), containsPair('title', 'Bot Chat'));
  });

  test('createSession sends only what was asked for', () async {
    gateway.rpc['session.create'] = (_) =>
        const RpcResult({'session_id': 'rt-1', 'stored_session_id': 's1'});

    final made = await api.createSession(profile: 'nova');
    expect((made.sessionId, made.storedId), ('rt-1', 's1'));
    expect(sent('session.create'), {
      'profile': 'nova',
      'cols': HermesLimits.terminalCols,
      'source': 'gui',
    });

    await api.createSession(
      profile: 'nova',
      title: 'Bot Chat',
      hidden: true,
      followProfileConfig: true,
      parentSessionId: 'p1',
    );
    expect(sent('session.create'), containsPair('parent_session_id', 'p1'));
    expect(sent('session.create'), containsPair('follow_profile_config', true));
  });

  test('a strict gateway: create goes again without the refused keys; '
      'calls name the bot, Stop the newest turn', () async {
    gateway.rpc['session.create'] = (p) => p.containsKey('cols')
        ? const RpcError(
            4001,
            'invalid_params',
            data: {
              'reason': 'invalid_params',
              'fields': ['cols', 'parent_session_id'],
            },
          )
        : const RpcResult({'session_id': 'rt-1', 'execution_generation': 3});

    await api.createSession(profile: 'nova', parentSessionId: 'p1');
    expect(sent('session.create'), {'profile': 'nova', 'source': 'gui'});

    // Each bot is served apart: a call on its session names it.
    await api.interrupt('rt-1');
    expect(sent('session.interrupt'), {
      'session_id': 'rt-1',
      'profile': 'nova',
      'execution_generation': 3,
    });
    await api.history('rt-1');
    expect(sent('session.history'), {'session_id': 'rt-1', 'profile': 'nova'});
    gateway.sendEvent(
      'message.start',
      sessionId: 'rt-1',
      payload: {'execution_generation': 4},
    );
    await client.events.firstWhere((e) => e.type == 'message.start');
    await api.interrupt('rt-1');
    expect(sent('session.interrupt'), containsPair('execution_generation', 4));
  });

  test('a canonical gateway: title, archive, undo and close go through '
      'session.mutate and session.detach', () async {
    const unknown = RpcError(-32601, 'unknown method');
    for (final m in [
      'session.title',
      'session.archive',
      'session.undo',
      'session.close',
    ]) {
      gateway.rpc[m] = (_) => unknown;
    }
    gateway.rpc['session.resume'] = (p) => RpcResult({
      'session_id': 'rt-1',
      'revision': 7,
      'execution_generation': 2,
      'subscription_id': 'sub-1',
      if (p['omit_messages'] != true)
        'messages': [
          {'role': 'user', 'row_id': 11},
          {'role': 'assistant', 'row_id': 12},
        ],
    });

    await api.setTitle('rt-1', 'Bot Chat');
    final rename = sent('session.mutate');
    expect(rename['request_id'], isA<String>());
    expect(rename..remove('request_id'), {
      'session_id': 'rt-1',
      'expected_revision': 7,
      'operation': 'rename',
      'payload': {'title': 'Bot Chat'},
    });
    await api.archiveSession(sessionId: 'rt-1', profile: 'nova');
    expect(sent('session.mutate')['payload'], {'archived': true});
    expect(await api.undoLastTurn('rt-1'), 1);
    expect(sent('session.mutate'), containsPair('expected_generation', 2));
    expect(sent('session.mutate')['payload'], {'target_message_id': 11});

    await api.closeSession('rt-1');
    expect(sent('session.detach'), {
      'session_id': 'rt-1',
      'subscription_id': 'sub-1',
    });
  });

  test('a refusal that names the session or no keys is not retried', () async {
    gateway.rpc['session.create'] = (_) => const RpcError(
      4001,
      'invalid_params',
      data: {
        'reason': 'invalid_params',
        'fields': ['profile'],
      },
    );
    expect(
      await caught(api.createSession(profile: 'nova')),
      isA<ServerFailure>(),
    );
    gateway.rpc['session.create'] = (_) =>
        const RpcError(4001, 'session not found');
    expect(
      await caught(api.createSession(profile: 'nova')),
      isA<ServerFailure>(),
    );
    expect(gateway.methods.where((m) => m == 'session.create'), hasLength(2));
  });

  test(
    'resumeSession defers the history; an answer without an id fails',
    () async {
      gateway.rpc['session.resume'] = (_) =>
          RpcResult(fixtureMap('session_resume.json')['result']);

      final r = await api.resumeSession(storedId: 's1', profile: 'nova');
      expect(r.sessionId, '5691ff8d');
      expect(sent('session.resume'), containsPair('defer_history', true));
      expect(sent('session.resume'), containsPair('omit_messages', true));

      gateway.rpc['session.resume'] = (_) => const RpcResult({'status': 'x'});
      expect(
        await caught(api.resumeSession(storedId: 's1', profile: 'nova')),
        isA<ProtocolFailure>(),
      );
    },
  );

  test(
    'the live session: history, undo, title, archive, compress, context',
    () async {
      gateway.rpc['session.history'] = (_) => const RpcResult({
        'messages': [
          {'role': 'user', 'text': 'hi'},
          'junk',
        ],
      });
      gateway.rpc['session.undo'] = (_) => const RpcResult({'removed': 2});
      gateway.rpc['session.compress'] = (_) => const RpcResult({
        'status': 'compressed',
        'summary': {'headline': 'Compressed'},
      });
      gateway.rpc['session.context_breakdown'] = (_) =>
          const RpcResult({'context_max': 100, 'context_used': 40});

      expect((await api.history('r1')).single.text, 'hi');
      expect(await api.undoLastTurn('r1'), 2);
      await api.setTitle('r1', 'New');
      expect(sent('session.title'), {'session_id': 'r1', 'title': 'New'});
      await api.archiveSession(sessionId: 'r1', profile: 'nova');
      expect(sent('session.archive'), {
        'session_id': 'r1',
        'archived': true,
        'profile': 'nova',
      });
      expect((await api.compress('r1')).text, 'Compressed');
      expect((await api.contextBreakdown('r1')).fraction, 0.4);
      for (final m in ['session.history', 'session.undo', 'session.compress']) {
        expect(sent(m), {'session_id': 'r1'});
      }
    },
  );

  test('turns, model and effort', () async {
    gateway.rpc['prompt.submit'] = (_) =>
        const RpcResult({'status': 'streaming'});

    expect(
      await api.submitPrompt(runtimeId: 'r1', profile: 'nova', text: 'hi'),
      'streaming',
    );
    expect(sent('prompt.submit'), {
      'session_id': 'r1',
      'profile': 'nova',
      'text': 'hi',
    });
    await api.interrupt('r1');
    expect(sent('session.interrupt'), {'session_id': 'r1'});

    await api.switchModel(
      runtimeId: 'r1',
      model: 'openrouter/anthropic/claude-4.5:beta',
      provider: 'openrouter',
    );
    expect(
      sent('slash.exec')['command'],
      'model openrouter/anthropic/claude-4.5:beta --provider openrouter',
    );
    for (final bad in ['x; rm -rf /', '--yolo', 'a b']) {
      expect(
        await caught(api.switchModel(runtimeId: 'r1', model: bad)),
        isA<ProtocolFailure>(),
      );
    }
    await api.setReasoningEffort(runtimeId: 'r1', effort: 'high');
    expect(sent('config.set'), {
      'session_id': 'r1',
      'key': 'reasoning',
      'value': 'high',
      'scope': 'session',
    });
  });

  test('attachments go out as base64; one over its cap never leaves', () async {
    gateway.rpc['file.attach'] = (_) =>
        const RpcResult({'attached': true, 'ref_text': '@file:a.txt'});

    final res = await api.attachFile(
      runtimeId: 'r1',
      bytes: utf8.encode('hello'),
      name: 'a.txt',
      mimeType: 'text/plain',
    );
    expect(res.refText, '@file:a.txt');
    expect(
      sent('file.attach')['data_url'],
      'data:text/plain;base64,${base64Encode(utf8.encode('hello'))}',
    );

    final calls = gateway.calls.length;
    expect(
      await caught(
        api.attachImageBytes(
          runtimeId: 'r1',
          bytes: List.filled(HermesLimits.maxImageBytes + 1, 0),
          filename: 'a.png',
        ),
      ),
      isA<ServerFailure>().having(
        (f) => f.rpcCode,
        'rpcCode',
        HermesProtocol.errImageTooLarge,
      ),
    );
    expect(
      await caught(
        api.attachFile(
          runtimeId: 'r1',
          bytes: List.filled(HermesLimits.maxFileBytes + 1, 0),
          name: 'big',
          mimeType: 'x/y',
        ),
      ),
      isA<ServerFailure>().having((f) => f.httpStatus, 'status', 413),
    );
    expect(gateway.calls.length, calls);
  });

  test('background work: a process that reports back, a delegated task; '
      'a check the gateway lacks is none', () async {
    gateway.rpc['process.list'] = (_) => const RpcResult({
      'processes': [
        {'status': 'running'},
        {'status': 'exited', 'notify_on_complete': true},
      ],
    });
    gateway.rpc['subagent.list'] = (_) =>
        const RpcResult({'subagents': <Object?>[], 'delegations': <Object?>[]});
    expect(await api.awaitsBackgroundWork('r1'), isFalse);
    expect(sent('process.list'), {'session_id': 'r1'});
    expect(sent('subagent.list'), {'session_id': 'r1'});

    for (final process in [
      {'status': 'running', 'notify_on_complete': true},
      {
        'status': 'running',
        'watch_patterns': ['ERROR'],
      },
    ]) {
      gateway.rpc['process.list'] = (_) => RpcResult({
        'processes': [process],
      });
      expect(await api.awaitsBackgroundWork('r1'), isTrue);
    }

    gateway.rpc['process.list'] = (_) =>
        const RpcError(HermesProtocol.errMethodNotFound, 'unknown');
    gateway.rpc['subagent.list'] = (_) => const RpcResult({
      'subagents': [
        {'subagent_id': 'sa-1', 'status': 'running'},
      ],
    });
    expect(await api.awaitsBackgroundWork('r1'), isTrue);

    gateway.rpc['subagent.list'] = (_) =>
        const RpcError(HermesProtocol.errMethodNotFound, 'unknown');
    expect(await api.awaitsBackgroundWork('r1'), isFalse);

    gateway.rpc['subagent.list'] = (_) => const RpcError(
      4001,
      'session not found or not owned by this transport',
    );
    await expectLater(
      api.awaitsBackgroundWork('r1'),
      throwsA(isA<ServerFailure>()),
    );
  });
}
