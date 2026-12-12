import 'dart:async';

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/platform/platform_channels.dart';
import '../../../core/platform/platform_info.dart';
import '../../../core/utils/app_logger.dart';
import 'realtime_link.dart';

part 'call_platform.g.dart';

/// The microphone permission, as the system answered.
enum MicAccess {
  granted,
  denied,

  /// Refused for good: only the system settings can give it back.
  blocked,
}

/// What the system says during a call.
sealed class CallSignal {
  const CallSignal();
}

/// The hang-up button of the call's notification row.
final class HangUpPressed extends CallSignal {
  const HangUpPressed();
}

/// A phone call took the audio (Android 12+ tells it apart).
final class PhoneCallStarted extends CallSignal {
  const PhoneCallStarted();
}

/// The system gave the microphone to another app, or back.
final class MicSilenced extends CallSignal {
  const MicSilenced({required this.silenced});

  final bool silenced;
}

/// The words of the call's ongoing notification row.
typedef CallNotice = ({String title, String body, String hangUp});

/// The phone's side of a voice call: the microphone permission, a
/// foreground service (type `microphone`) so the call goes on with the
/// screen off, and the system's signals. A real seam: platforms without
/// it, and tests, get [NoCallPlatform].
abstract interface class CallPlatform {
  /// Whether voice calls work here at all. False hides the feature and
  /// skips the server check.
  bool get supported;

  Future<MicAccess> requestMicrophone();

  /// The call started: shows its row and keeps the microphone with the
  /// screen off. Call it while the app is on screen.
  Future<void> callStarted(CallNotice notice);
  Future<void> callEnded();
  Stream<CallSignal> get signals;

  /// A new line to the Realtime provider.
  RealtimeLink newLink();
}

/// No voice calls: iOS for now, other platforms and tests.
class NoCallPlatform implements CallPlatform {
  const NoCallPlatform();

  @override
  bool get supported => false;

  @override
  Future<MicAccess> requestMicrophone() async => MicAccess.denied;

  @override
  Future<void> callStarted(CallNotice notice) async {}

  @override
  Future<void> callEnded() async {}

  @override
  Stream<CallSignal> get signals => const Stream.empty();

  @override
  RealtimeLink newLink() =>
      throw UnsupportedError('no voice calls on this platform');
}

/// Android, over [PlatformChannels.call] and [PlatformChannels.callEvents]
/// (`CallService.kt`, `MainActivity.kt`).
class AndroidCallPlatform implements CallPlatform {
  AndroidCallPlatform();

  static const _channel = MethodChannel(PlatformChannels.call);
  static const _events = EventChannel(PlatformChannels.callEvents);

  @override
  bool get supported => true;

  @override
  Future<MicAccess> requestMicrophone() async {
    try {
      return switch (await _channel.invokeMethod<String>('microphone')) {
        'granted' => MicAccess.granted,
        'blocked' => MicAccess.blocked,
        _ => MicAccess.denied,
      };
    } on PlatformException catch (e) {
      log.w('microphone permission not asked', error: e);
      return MicAccess.denied;
    }
  }

  @override
  Future<void> callStarted(CallNotice notice) async {
    try {
      await _channel.invokeMethod<void>('start', {
        'title': notice.title,
        'body': notice.body,
        'hangUp': notice.hangUp,
      });
    } on PlatformException catch (e) {
      // The call still works on screen; it stops when the app leaves it.
      log.w('call service refused', error: e);
    }
  }

  @override
  Future<void> callEnded() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException catch (e) {
      log.w('call service did not stop', error: e);
    }
  }

  @override
  late final Stream<CallSignal> signals = _events
      .receiveBroadcastStream()
      .map<CallSignal?>(
        (event) => switch (event) {
          {'type': 'hangUp'} => const HangUpPressed(),
          {'type': 'phoneCall'} => const PhoneCallStarted(),
          {'type': 'micSilenced', 'silenced': final bool silenced} =>
            MicSilenced(silenced: silenced),
          _ => null,
        },
      )
      .where((s) => s != null)
      .cast<CallSignal>();

  @override
  RealtimeLink newLink() => WebRtcRealtimeLink();
}

/// The platform's voice-call side, picked by [platformInfoProvider].
@Riverpod(keepAlive: true)
CallPlatform callPlatform(Ref ref) => ref.watch(platformInfoProvider).isAndroid
    ? AndroidCallPlatform()
    : const NoCallPlatform();
