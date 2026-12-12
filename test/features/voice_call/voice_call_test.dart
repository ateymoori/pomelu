import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/core/config/app_config.dart';
import 'package:hermes/features/connection/presentation/connection_providers.dart';
import 'package:hermes/features/voice_call/data/call_platform.dart';
import 'package:hermes/features/voice_call/domain/call_failure.dart';
import 'package:hermes/features/voice_call/domain/call_state.dart';
import 'package:hermes/features/voice_call/presentation/talk_capability.dart';
import 'package:hermes/features/voice_call/presentation/voice_call_controller.dart';
import 'package:hermes/hermes/auth/auth_credential.dart';
import 'package:hermes/hermes/hermes_failure.dart';

import '../../support/fake_gateway.dart';
import 'call_harness.dart';

const _notice = (title: 'Voice call', body: 'On', hangUp: 'End');

/// The app with one server ([api]) and one phone ([platform]).
class _App {
  _App({FakeTalkApi? api, CallPlatform? platform})
    : api = api ?? FakeTalkApi(),
      platform = platform ?? FakeCallPlatform(),
      client = FakeClient() {
    container = ProviderContainer(
      overrides: callOverrides(
        api: this.api,
        platform: this.platform,
        client: client,
      ),
    );
    container.listen(voiceCallAvailableProvider, (_, _) {});
  }

  final FakeTalkApi api;
  final CallPlatform platform;
  final FakeClient client;
  late final ProviderContainer container;

  FakeCallPlatform get phone => platform as FakeCallPlatform;
  VoiceCall get call => container.read(voiceCallProvider.notifier);
  CallState get state => container.read(voiceCallProvider);
  bool get available => container.read(voiceCallAvailableProvider);

  Future<void> settle() => pumpEventQueue();

  /// A call up and live.
  Future<void> live() async {
    await call.start(_notice);
    phone.link.ready();
    await settle();
  }

  void dispose() => container.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('detection', () {
    test('a ready server shows the call', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      expect(app.available, isTrue);
      app.dispose();
    });

    test('no plugin, refused, timed out or malformed: hidden, quietly', () async {
      for (final answer in <Object>[
        const NotSupportedFailure('404'),
        const UnauthorizedFailure('401'),
        const ForbiddenFailure('403'),
        const OutcomeUnknownFailure('timeout'),
        const ProtocolFailure('bad json'),
      ]) {
        final app = _App(api: FakeTalkApi(status: answer));
        expect(await app.container.read(talkCapabilityProvider.future), isNull);
        expect(app.available, isFalse, reason: '$answer');
        app.dispose();
      }
    });

    test('a phone that cannot call asks the server nothing', () async {
      final app = _App(platform: const NoCallPlatform());
      await app.container.read(talkCapabilityProvider.future);
      expect((app.available, app.api.statusReads), (false, 0));
      app.dispose();
    });

    test('read again on reconnect: a removed plugin hides the call', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      app.api.status = const NotSupportedFailure('404');
      app.client.goOffline();
      await app.settle();
      app.client.goOnline();
      await app.settle();
      expect(app.available, isFalse);
      app.dispose();
    });

    test('a network blip after a good answer keeps it', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      app.api.status = const NetworkFailure('down');
      await app.container.read(talkCapabilityProvider.notifier).refresh();
      expect(app.available, isTrue);
      app.dispose();
    });
  });

  group('a call', () {
    test('asks the mic, starts the service, mints one session, goes '
        'live', () async {
      final app = _App();
      await app.call.start(_notice);
      expect(app.state.phase, CallPhase.connecting);
      expect(
        (app.phone.micAsks, app.phone.started, app.api.sessions),
        (1, 1, 1),
      );
      expect(app.phone.link.session!.clientSecret, 'ek_1');
      app.phone.link.ready();
      await app.settle();
      expect(app.state.phase, CallPhase.live);
      app.dispose();
    });

    test('a second tap while one starts or runs starts nothing', () async {
      final app = _App();
      final first = app.call.start(_notice);
      await app.call.start(_notice);
      await first;
      await app.call.start(_notice);
      expect((app.api.sessions, app.phone.links.length), (1, 1));
      app.dispose();
    });

    test('hang up closes the line and the service, with no message', () async {
      final app = _App();
      await app.live();
      app.call.hangUp();
      expect(app.phone.link.closed, isTrue);
      expect(app.phone.ended, 1);
      expect((app.state.active, app.state.ended), (false, CallEnd.hungUp));
      app.dispose();
    });

    test('the row hang-up button ends it too', () async {
      final app = _App();
      await app.live();
      app.phone.signal(const HangUpPressed());
      await app.settle();
      expect(app.state.ended, CallEnd.hungUp);
      app.dispose();
    });

    test('mic refused, or refused for good: no session is spent', () async {
      for (final (access, end) in [
        (MicAccess.denied, CallEnd.micDenied),
        (MicAccess.blocked, CallEnd.micBlocked),
      ]) {
        final app = _App();
        app.phone.mic = access;
        await app.call.start(_notice);
        expect((app.state.ended, app.api.sessions), (end, 0));
        expect(app.phone.started, 0);
        app.dispose();
      }
    });

    test('a refused mint ends with its reason and stops the service', () async {
      final app = _App();
      app.api.sessionFailures.add(
        const ServerFailure('HTTP 503', httpStatus: 503),
      );
      await app.call.start(_notice);
      expect(app.state.ended, CallEnd.serverSignIn);
      expect((app.phone.started, app.phone.ended), (1, 1));
      app.dispose();
    });

    test('a mint that finds the plugin gone hides the button', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      app.api.sessionFailures.add(const NotSupportedFailure('404'));
      app.api.status = const NotSupportedFailure('404');
      await app.call.start(_notice);
      await app.settle();
      expect(app.state.ended, CallEnd.unavailable);
      expect(app.available, isFalse);
      app.dispose();
    });

    test('the plugin removed mid-call: the next check ends it once', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      await app.live();
      app.api.status = readyStatus.copyWith(configured: false);
      await app.container.read(talkCapabilityProvider.notifier).refresh();
      expect(app.state.ended, CallEnd.unavailable);
      expect(app.state.endCount, 1);
      app.dispose();
    });

    test('a dropped line is dialled once with a fresh session', () async {
      final app = _App();
      await app.live();
      app.phone.link.fail();
      await app.settle();
      expect(app.state.phase, CallPhase.reconnecting);
      expect(app.phone.links.first.closed, isTrue);
      expect(app.phone.link.session!.clientSecret, 'ek_2');
      app.phone.link.ready();
      await app.settle();
      expect(app.state.phase, CallPhase.live);
      app.dispose();
    });

    test('a network that stays down ends the call after a while', () {
      fakeAsync((time) {
        final app = _App();
        unawaited(app.call.start(_notice));
        time.flushMicrotasks();
        app.phone.link.ready();
        time.flushMicrotasks();
        app.phone.openFailures.addAll(
          List.filled(20, const OfferFailure()),
        );
        app.phone.link.fail();
        time.elapse(
          AppConfig.callRedialBackoff * (AppConfig.callRedialTries - 1),
        );
        expect(app.state.phase, CallPhase.reconnecting);
        time.elapse(AppConfig.callRedialBackoff * 2);
        expect(app.state.ended, CallEnd.network);
        app.dispose();
      });
    });

    test('a second drop before the line is back ends the call', () async {
      final again = _App();
      await again.live();
      again.phone.link.fail();
      await again.settle();
      again.phone.link.fail();
      await again.settle();
      expect(again.state.ended, CallEnd.connectionLost);
      expect(again.api.sessions, 2);
      again.dispose();
    });

    test('an expired secret is never reused: a new session is minted', () async {
      final app = _App();
      app.phone.openFailures.add(const OfferFailure(401));
      await app.call.start(_notice);
      await app.settle();
      expect(app.api.sessions, 2);
      expect(app.phone.link.session!.clientSecret, 'ek_2');
      app.dispose();
    });

    test('a network that does not come back in time is dialled again', () {
      fakeAsync((time) {
        final app = _App();
        unawaited(app.call.start(_notice));
        time.flushMicrotasks();
        app.phone.link.ready();
        time.flushMicrotasks();
        app.phone.link.drop();
        time.flushMicrotasks();
        expect(app.state.phase, CallPhase.reconnecting);
        expect(app.api.sessions, 1);
        time.elapse(AppConfig.callRecoverGrace);
        expect(app.api.sessions, 2);
        app.dispose();
      });
    });

    test('a network that comes back keeps the same line', () {
      fakeAsync((time) {
        final app = _App();
        unawaited(app.call.start(_notice));
        time.flushMicrotasks();
        app.phone.link.ready();
        app.phone.link.drop();
        time.flushMicrotasks();
        app.phone.link.ready();
        time.flushMicrotasks();
        time.elapse(AppConfig.callRecoverGrace * 2);
        expect((app.state.phase, app.api.sessions), (CallPhase.live, 1));
        app.dispose();
      });
    });

    test('the provider limit ends it with "try later"', () async {
      final app = _App();
      await app.live();
      app.phone.link.emit({
        'type': 'error',
        'error': {'code': 'rate_limit_exceeded'},
      });
      await app.settle();
      expect(app.state.ended, CallEnd.limit);
      app.dispose();
    });

    test('a phone call ends it; a silenced mic is shown, not ended', () async {
      final app = _App();
      await app.live();
      app.phone.signal(const MicSilenced(silenced: true));
      await app.settle();
      expect((app.state.active, app.state.micSilenced), (true, true));
      app.phone.signal(const PhoneCallStarted());
      await app.settle();
      expect(app.state.ended, CallEnd.phoneCall);
      app.dispose();
    });

    test('a server switch or a sign-out ends it and frees the mic', () async {
      final app = _App();
      await app.live();
      app.container.read(testGatewayProvider.notifier).gateway = FakeClient();
      await app.settle();
      expect(app.state.ended, CallEnd.serverChanged);
      expect((app.phone.link.closed, app.phone.ended), (true, 1));
      app.dispose();

      final out = _App();
      await out.live();
      await out.container
          .read(credentialProvider.notifier)
          .set(const NoCredential());
      await out.settle();
      expect(out.state.ended, CallEnd.signedOut);
      expect(out.phone.link.closed, isTrue);
      out.dispose();
    });

    test('muted stays muted on a new line, from its first sample', () async {
      final app = _App();
      await app.live();
      app.call.toggleMute();
      expect(app.phone.link.muted, isTrue);
      app.phone.link.fail();
      await app.settle();
      expect(app.phone.links.length, 2);
      expect(app.phone.link.openedMuted, isTrue);
      app.dispose();
    });

    test('the voice goes to a headset as it comes, and back as it goes', () async {
      final app = _App();
      await app.live();
      expect((app.state.route, app.phone.used), (
        AudioRoute.speaker,
        AudioRoute.speaker,
      ));
      app.call.useRoute(AudioRoute.earpiece);
      app.phone.routesNow([...app.phone.routes, AudioRoute.bluetooth]);
      await app.settle();
      expect((app.state.route, app.phone.used), (
        AudioRoute.bluetooth,
        AudioRoute.bluetooth,
      ));
      app.phone.routesNow([AudioRoute.speaker, AudioRoute.earpiece]);
      await app.settle();
      // Back to the built-in route the user picked last.
      expect(app.state.route, AudioRoute.earpiece);
      app.dispose();
    });

    test('a new line waits until the old one has let go of the audio', () async {
      final app = _App();
      await app.live();
      final old = app.phone.link..closing = Completer<void>();
      old.fail();
      await app.settle();
      expect(app.phone.links.length, 1);
      old.closing!.complete();
      await app.settle();
      expect(app.phone.links.length, 2);
      app.dispose();
    });

    test('a line that never opens is dialled again, then the call ends', () {
      fakeAsync((time) {
        final app = _App();
        unawaited(app.call.start(_notice));
        time
          ..flushMicrotasks()
          ..elapse(AppConfig.callConnectDeadline);
        expect(app.api.sessions, 2);
        time.elapse(AppConfig.callConnectDeadline);
        expect(app.state.ended, CallEnd.connectionLost);
        app.dispose();
      });
    });

    test('a redial over a network still down tries again for a while', () {
      fakeAsync((time) {
        final app = _App();
        unawaited(app.call.start(_notice));
        time.flushMicrotasks();
        app.phone.link.ready();
        time.flushMicrotasks();
        app.api.sessionFailures.addAll([
          const NetworkFailure('down'),
          const NetworkFailure('down'),
        ]);
        app.phone.link.fail();
        time
          ..flushMicrotasks()
          ..elapse(AppConfig.callRedialBackoff * 2);
        expect(app.state.phase, CallPhase.reconnecting);
        expect((app.api.sessions, app.phone.links.length), (4, 2));
        app.phone.link.ready();
        time.flushMicrotasks();
        expect(app.state.phase, CallPhase.live);
        app.dispose();
      });
    });

    test('a server error while re-reading the plugin keeps the call', () async {
      final app = _App();
      await app.container.read(talkCapabilityProvider.future);
      await app.live();
      app.api.status = const ServerFailure('busy', httpStatus: 503);
      await app.container.read(talkCapabilityProvider.notifier).refresh();
      await app.settle();
      expect(app.state.phase, CallPhase.live);
      app.dispose();
    });

    test('a tool call runs through Hermes while the call goes on', () async {
      final app = _App();
      await app.live();
      app.phone.link
        ..emit({'type': 'response.created'})
        ..emit({
          'type': 'response.function_call_arguments.done',
          'call_id': 'c1',
          'name': 'hermes_ask',
          'arguments': '{"question": "news"}',
        })
        ..emit({'type': 'response.done'});
      await app.settle();
      expect(app.api.tools.single.$1, 'hermes_ask');
      expect(app.phone.link.sent.last, {'type': 'response.create'});
      expect(app.state.phase, CallPhase.live);
      app.dispose();
    });
  });
}
