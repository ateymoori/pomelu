import 'package:flutter_test/flutter_test.dart';
import 'package:hermes/features/voice_call/domain/call_failure.dart';
import 'package:hermes/features/voice_call/domain/call_state.dart';
import 'package:hermes/features/voice_call/domain/talk_support.dart';
import 'package:hermes/hermes/hermes_failure.dart';

import 'call_harness.dart';

/// Which servers can take a call, and what each failure tells the user.
void main() {
  group('a server can take a call only when', () {
    test('the plugin is ready in native mode at 0.25.0 or later', () {
      expect(talkCallable(readyStatus), isTrue);
      expect(talkCallable(readyStatus.copyWith(version: '0.26.1')), isTrue);
      expect(talkCallable(readyStatus.copyWith(version: 'v1.0')), isTrue);
    });

    test('nothing answered, or not ok', () {
      expect(talkCallable(null), isFalse);
      expect(talkCallable(readyStatus.copyWith(ok: false)), isFalse);
    });

    test('installed but its auth lane is not ready', () {
      expect(talkCallable(readyStatus.copyWith(configured: false)), isFalse);
    });

    test('a voice mode the app does not carry', () {
      for (final mode in ['cascade', 'live', '']) {
        expect(talkCallable(readyStatus.copyWith(voiceMode: mode)), isFalse);
      }
    });

    test('an older or unreadable plugin version', () {
      for (final v in ['0.24.9', '0.9', '', 'dev']) {
        expect(talkCallable(readyStatus.copyWith(version: v)), isFalse);
      }
    });
  });

  group('a failed start says why, never in the server words', () {
    ServerFailure http(int status, [Object? detail]) => ServerFailure(
      'HTTP $status',
      httpStatus: status,
      data: detail == null ? null : {'detail': detail},
    );

    test('the session mint', () {
      expect(callEndFor(http(503)), CallEnd.serverSignIn);
      expect(callEndFor(http(502)), CallEnd.provider);
      expect(
        callEndFor(http(502, 'Realtime mint failed: 429 rate_limit_exceeded')),
        CallEnd.limit,
      );
      expect(callEndFor(http(409)), CallEnd.voiceMode);
      expect(callEndFor(http(400)), CallEnd.serverSettings);
      expect(callEndFor(http(500)), CallEnd.failed);
      expect(
        callEndFor(const NotSupportedFailure('gone')),
        CallEnd.unavailable,
      );
      expect(callEndFor(const UnauthorizedFailure('401')), CallEnd.notAllowed);
      expect(callEndFor(const ForbiddenFailure('403')), CallEnd.notAllowed);
      expect(callEndFor(const NetworkFailure('down')), CallEnd.network);
      expect(callEndFor(const OutcomeUnknownFailure('t')), CallEnd.network);
    });

    test('the provider and the microphone', () {
      expect(callEndFor(const OfferFailure(429)), CallEnd.limit);
      expect(callEndFor(const OfferFailure(500)), CallEnd.provider);
      expect(callEndFor(const OfferFailure()), CallEnd.network);
      expect(callEndFor(const MicUnavailable()), CallEnd.micBusy);
      expect(callEndFor(StateError('bug')), CallEnd.failed);
    });

    test('an offer failure never prints the answer it got', () {
      expect('${const OfferFailure(401)}', 'OfferFailure(401)');
    });
  });
}
