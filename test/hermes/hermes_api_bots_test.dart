import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/hermes/api/hermes_api.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/hermes_failure.dart';
import 'package:hermes/hermes/models/bot_screen.dart';

import 'support/api_harness.dart';
import 'support/loopback_gateway.dart';

/// [HermesApi] over the socket: gateway errors, bots and the bot screen.
void main() {
  setUpApi(connect: true);

  Map<String, dynamic> sent(String method) =>
      gateway.calls.lastWhere((c) => c.method == method).params;

  test('a gateway error keeps its code', () async {
    gateway.rpc['session.title'] = (_) =>
        const RpcError(HermesProtocol.errSessionNotFound, 'gone');
    expect(
      await caught(api.setTitle('r1', 'x')),
      isA<ServerFailure>().having(
        (f) => f.rpcCode,
        'rpcCode',
        HermesProtocol.errSessionNotFound,
      ),
    );
  });

  test('a turn the gateway refuses (chat open elsewhere, or full) is a '
      'busy session, and says which', () async {
    gateway.rpc['prompt.submit'] = (_) => const RpcError(
      HermesProtocol.errSessionBusy,
      'This chat is open in another Hermes window/terminal.',
      data: {'reason': HermesProtocol.sessionNotOwned},
    );
    final elsewhere = await caught(
      api.submitPrompt(runtimeId: 'r1', profile: 'nova', text: 'hi'),
    );
    expect(elsewhere, isA<SessionBusyFailure>());
    expect((elsewhere! as SessionBusyFailure).openElsewhere, isTrue);

    gateway.rpc['prompt.submit'] = (_) => const RpcError(
      HermesProtocol.errSessionBusy,
      'Active session limit reached',
      data: {'reason': 'MAX_CONCURRENT_SESSIONS'},
    );
    final full = await caught(
      api.submitPrompt(runtimeId: 'r1', profile: 'nova', text: 'hi'),
    );
    expect((full! as SessionBusyFailure).openElsewhere, isFalse);
  });

  test('a title another session holds is a title conflict', () async {
    gateway.rpc['session.title'] = (p) => RpcError(
      HermesProtocol.errTitleRejected,
      "Title '${p['title']}' is already in use by session s9",
    );
    expect(
      await caught(api.setTitle('r1', 'Bot Chat')),
      isA<TitleInUseFailure>(),
    );
    gateway.rpc['session.title'] = (_) =>
        const RpcError(HermesProtocol.errTitleRejected, 'Title too long');
    expect(
      await caught(api.setTitle('r1', 'x')),
      isNot(isA<TitleInUseFailure>()),
    );
  });

  test('a bot: create, picture, and a name that keeps the rest', () async {
    gateway.rpc['profiles.create'] = (_) => const RpcResult({'ok': true});
    gateway.rpc['profiles.set_asset'] = (_) => const RpcResult({'ok': true});
    gateway.rpc['profiles.list'] = (_) => const RpcResult({
      'profiles': [
        {
          'name': 'nova',
          'ui_meta_revisions': {'hermes-bots': 2},
          'ui_meta': {
            'hermes-bots': {'color': '#f00', 'chat': 'old', 'title': 'Old'},
            'other': {'x': 1},
          },
        },
      ],
    });
    final answers = [
      {
        'applied': {
          'ui_meta': false,
          'ui_meta_conflicts': {'hermes-bots': <String, Object?>{}},
        },
      },
      {
        'applied': {'ui_meta': true},
      },
    ];
    gateway.rpc['profiles.configure'] = (_) => RpcResult(answers.removeAt(0));

    await api.createProfile('nova');
    expect(sent('profiles.create'), {'name': 'nova'});
    await api.setAvatar('nova', 'AAAA');
    expect(sent('profiles.set_asset'), {
      'name': 'nova',
      'asset': 'avatar',
      'data': 'AAAA',
    });
    await api.setAvatar('nova', null);
    expect(sent('profiles.set_asset'), containsPair('clear', true));

    // The first write lost a race: it is redone on the newer entry.
    await api.setBotTitle('nova', 'Nova');
    expect(
      gateway.calls.where((c) => c.method == 'profiles.configure'),
      hasLength(2),
    );
    expect(sent('profiles.configure'), {
      'name': 'nova',
      'ui_meta': {
        'hermes-bots': {'color': '#f00', 'title': 'Nova'},
      },
      'ui_meta_expected_revisions': {'hermes-bots': 2},
    });
  });
  test('a bot screen: status, start, a still, a way in, control both '
      'ways; an older gateway has none', () async {
    const lease = {'holder': 'agent', 'viewer_hash': null, 'epoch': 3};
    const status = {
      'profile': 'nova',
      'supported': true,
      'installed': true,
      'running': true,
      'lease': lease,
      'profile_key': '/home/a/.hermes/profiles/nova',
    };
    gateway.rpc['display.status'] = (_) => const RpcResult(status);
    gateway.rpc['display.start'] = (_) => const RpcResult(status);
    gateway.rpc['display.thumbnail'] = (_) =>
        const RpcResult({'data_url': null, 'suppressed': 'human_has_control'});
    gateway.rpc['display.observe'] = (_) => const RpcResult({
      ...status,
      'ticket': 't/k',
      'path': '/api/display/ws',
      'viewer_id': 'viewer-1',
    });
    gateway.rpc['display.lease.acquire'] = (_) => const RpcResult({
      'lease': {'holder': 'human', 'viewer_hash': '63a9e8a8c2d8', 'epoch': 4},
    });
    gateway.rpc['display.lease.release'] = (_) => const RpcResult({
      'lease': {'holder': 'robot', 'epoch': 5},
    });

    final screen = (await api.screenStatus('nova'))!;
    expect(sent('display.status'), {'profile': 'nova'});
    expect(
      (screen.available, screen.running, screen.lease.epoch),
      (true, true, 3),
    );
    await api.startScreen('nova');
    expect(sent('display.start'), {'profile': 'nova'});
    expect(await api.screenThumbnail('nova'), isNull);

    final way = await api.observeScreen('nova', viewerId: 'old');
    expect(sent('display.observe'), {'profile': 'nova', 'viewer_id': 'old'});
    expect(way.viewerId, 'viewer-1');
    expect(way.stream.scheme, 'ws');
    expect(way.stream.path, endsWith('/api/display/ws'));
    expect(way.stream.queryParameters, {'display_ticket': 't/k'});

    // The holder knows itself by the hash of its viewer id.
    final held = await api.takeOverScreen('nova', way.viewerId);
    expect(sent('display.lease.acquire'), {
      'profile': 'nova',
      'viewer_id': 'viewer-1',
    });
    expect(held.heldBy(screenViewerHash(way.viewerId)), isTrue);
    final back = await api.handBackScreen('nova', force: true);
    expect(sent('display.lease.release'), {'profile': 'nova', 'force': true});
    expect(back.holder, ScreenHolder.agent);

    gateway.rpc['display.status'] = (_) =>
        const RpcError(HermesProtocol.errMethodNotFound, 'method not found');
    expect(await api.screenStatus('nova'), isNull);
  });
}
