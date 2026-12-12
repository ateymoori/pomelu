import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/hermes/api/hermes_api.dart';
import 'package:hermes/hermes/hermes_constants.dart';
import 'package:hermes/hermes/hermes_failure.dart';

import '../support/fixtures.dart';
import 'support/api_harness.dart';
import 'support/loopback_gateway.dart';

/// [HermesApi] over the dashboard's REST routes.
void main() {
  setUpApi();

  SeenRequest last() => gateway.requests.last;

  test('deleting a bot is the dashboard route', () async {
    gateway.routes['DELETE /api/profiles/my%20bot'] = (_) =>
        reply({'ok': true});
    await api.deleteProfile('my bot');
    expect(last().method, 'DELETE');
  });

  test('stored sessions: one row, the newest page, escaped ids', () async {
    gateway.routes['GET /api/sessions/a%20b%2Fc'] = (_) =>
        reply({'id': 'a b/c', 'end_reason': 'compression'});
    gateway.routes['GET /api/sessions/s1/messages'] = (_) => reply({
      'messages': [
        {'role': 'user', 'content': 'hi'},
      ],
    });

    final row = await api.storedSession(storedId: 'a b/c', profile: 'nova');
    expect((row.profile, row.endReason), ('nova', 'compression'));
    final msgs = await api.storedMessages(storedId: 's1', profile: 'nova');
    expect(msgs.single.body, 'hi');
    expect(last().query, {
      'profile': 'nova',
      'limit': '${HermesLimits.storedMessagesPage}',
      'order': 'latest',
      'inline_images': 'false',
    });
    expect(
      await caught(api.storedSession(storedId: '..', profile: 'nova')),
      isA<ProtocolFailure>(),
    );
  });

  test('Hermes Talk: status, a session, a tool, runs', () async {
    const base = '/api/plugins/hermes-talk';
    gateway.routes['GET $base/status'] = (_) => reply({
      'ok': true,
      'configured': true,
      'source': 'codex-oauth',
      'voiceMode': 'native',
      'version': '0.25.0',
      'voices': ['cedar'],
    });
    gateway.routes['POST $base/session'] = (_) => reply({
      'ok': true,
      'clientSecret': 'ek_live',
      'expiresAt': 1765500000000,
      'offerUrl': 'https://api.openai.com/v1/realtime/calls',
      'model': 'gpt-realtime-2.1',
      'voice': 'cedar',
      'authSource': 'codex-oauth',
      'voiceMode': 'native',
    });
    gateway.routes['POST $base/tool'] = (_) =>
        reply({'ok': true, 'output': 'It is sunny'});
    gateway.routes['GET $base/runs'] = (_) => reply({
      'ok': true,
      'runs': [
        {'runId': 3, 'kind': 'agent', 'status': 'running', 'output': ''},
      ],
    });

    final status = await api.talkStatus();
    expect((status.configured, status.voiceMode), (true, 'native'));
    final session = await api.talkSession();
    expect(last().body, <String, Object?>{});
    expect(session.clientSecret, 'ek_live');
    expect('$session', isNot(contains('ek_live')));
    expect(await api.talkTool('weather', {'city': 'Oslo'}), 'It is sunny');
    expect(last().body, {
      'name': 'weather',
      'arguments': {'city': 'Oslo'},
    });
    expect((await api.talkRuns()).single.running, isTrue);
  });

  test('Hermes Talk: absent is not supported; a session needs a '
      'secret', () async {
    expect(await caught(api.talkStatus()), isA<NotSupportedFailure>());
    gateway.routes['POST /api/plugins/hermes-talk/session'] = (_) =>
        reply({'ok': true, 'offerUrl': 'https://x'});
    expect(await caught(api.talkSession()), isA<ProtocolFailure>());
    gateway.routes['POST /api/plugins/hermes-talk/session'] = (_) =>
        reply({'detail': 'Codex sign-in expired'}, status: 503);
    final failure = await caught(api.talkSession());
    expect((failure! as ServerFailure).httpStatus, 503);
  });

  test('a bot: skills, toolsets, soul read and written', () async {
    gateway.routes['GET /api/skills'] = (_) =>
        reply(fixtureJson('skills.json'));
    gateway.routes['GET /api/tools/toolsets'] = (_) =>
        reply(fixtureJson('toolsets.json'));
    gateway.routes['GET /api/profiles/nova/soul'] = (_) =>
        reply(fixtureJson('soul.json'));
    gateway.routes['PUT /api/profiles/nova/soul'] = (_) => reply({'ok': true});

    expect(await api.skills('nova'), isNotEmpty);
    expect(last().query, {'profile': 'nova'});
    expect(await api.toolsets('nova'), isNotEmpty);
    expect((await api.soul('nova')).exists, isTrue);
    await api.saveSoul('nova', '# Nova');
    expect(last().body, {'content': '# Nova'});
  });

  test('a route an older gateway lacks is not supported', () async {
    expect(await caught(api.skills('nova')), isA<NotSupportedFailure>());
    expect(await caught(api.restartGateway()), isA<NotSupportedFailure>());
    expect(
      await caught(api.transcribe(bytes: [1], mimeType: 'audio/m4a')),
      isA<NotSupportedFailure>(),
    );
  });

  test('cron jobs: list, pause, resume, run, delete, a gone one', () async {
    gateway.routes['GET /api/cron/jobs'] = (_) =>
        reply(fixtureJson('cron_jobs.json'));
    for (final a in ['pause', 'resume', 'trigger']) {
      gateway.routes['POST /api/cron/jobs/j%2F1/$a'] = (_) =>
          reply({'id': 'j/1', 'state': a});
    }
    gateway.routes['DELETE /api/cron/jobs/j%2F1'] = (_) => reply({'ok': true});

    expect(await api.cronJobs('nova'), isNotEmpty);
    expect((await api.pauseCronJob('nova', 'j/1')).state, 'pause');
    expect((await api.resumeCronJob('nova', 'j/1')).state, 'resume');
    expect((await api.runCronJob('nova', 'j/1')).state, 'trigger');
    await api.deleteCronJob('nova', 'j/1');
    expect(last().method, 'DELETE');
    expect(last().query, {'profile': 'nova'});

    final gone = await caught(api.pauseCronJob('nova', 'other'));
    expect(
      gone,
      isA<ServerFailure>().having((f) => f.httpStatus, 'status', 404),
    );
  });

  test(
    'speech to text posts a data URL for the bot; too big never leaves',
    () async {
      gateway.routes['POST /api/audio/transcribe'] = (_) =>
          reply({'transcript': 'hello'});

      expect(
        await api.transcribe(
          bytes: [1, 2],
          mimeType: 'audio/m4a',
          profile: 'nova',
        ),
        'hello',
      );
      expect(last().query, {'profile': 'nova'});
      expect(last().body, {
        'data_url': 'data:audio/m4a;base64,AQI=',
        'mime_type': 'audio/m4a',
      });
      final before = gateway.requests.length;
      expect(
        await caught(
          api.transcribe(
            bytes: List.filled(HermesLimits.maxAudioBytes + 1, 0),
            mimeType: 'audio/m4a',
          ),
        ),
        isA<ServerFailure>().having((f) => f.httpStatus, 'status', 413),
      );
      expect(gateway.requests.length, before);
    },
  );

  test(
    'text to speech posts the text for the bot and reads the audio',
    () async {
      gateway.routes['POST /api/audio/speak'] = (_) =>
          reply({'ok': true, 'data_url': 'data:audio/mpeg;base64,AQI='});

      final audio = await api.speak(text: 'Hi **there**', profile: 'nova');
      expect(audio.bytes, [1, 2]);
      expect(audio.mimeType, 'audio/mpeg');
      expect(last().query, {'profile': 'nova'});
      expect(last().body, {'text': 'Hi **there**'});
    },
  );

  test('a file size is asked as its first byte only', () async {
    gateway.routes['GET /api/files/download'] = (_) =>
        reply('x', status: 206, headers: {'content-range': 'bytes 0-0/26624'});

    expect(await api.mediaSize('/home/a/handoff/notes.md'), 26624);
    expect(last().headers.value('range'), 'bytes=0-0');
    expect(last().query, {'path': '/home/a/handoff/notes.md'});
  });

  test('a long recording is encoded apart and still goes out', () async {
    gateway.routes['POST /api/audio/transcribe'] = (_) =>
        reply({'transcript': 'long'});
    final bytes = List.filled(HermesLimits.offloadJsonBytes, 1);

    expect(await api.transcribe(bytes: bytes, mimeType: 'audio/m4a'), 'long');
  });

  test('restart, update and their status', () async {
    gateway.routes['POST /api/gateway/restart'] = (_) =>
        reply({'ok': true, 'name': 'gateway-restart'});
    gateway.routes['POST /api/hermes/update'] = (_) => reply({
      'ok': false,
      'error': 'update_not_in_place',
      'message': 'Run it by hand',
    });
    gateway.routes['GET /api/hermes/update/check'] = (_) =>
        reply({'behind': 3, 'update_available': true, 'can_apply': true});
    gateway.routes['GET /api/actions/hermes-update/status'] = (_) => reply({
      'name': 'hermes-update',
      'running': true,
      'lines': ['a'],
    });

    expect((await api.restartGateway()).ok, isTrue);
    expect((await api.startUpdate()).refusal, 'Run it by hand');
    final check = await api.checkUpdate();
    expect((check.updateAvailable, check.unknown), (true, false));
    expect(last().query, {'force': 'true'});
    expect((await api.actionStatus('hermes-update')).running, isTrue);
    expect(last().query, {'lines': '${HermesLimits.actionLogLines}'});
  });
}
