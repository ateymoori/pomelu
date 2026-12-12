import 'package:freezed_annotation/freezed_annotation.dart';

part 'call_state.freezed.dart';

/// Where a voice call is. Only [idle] has no call.
enum CallPhase { idle, starting, connecting, live, reconnecting }

/// What the voice is doing while [CallPhase.live].
enum CallActivity { listening, thinking, speaking, working }

/// Where the voice is heard. A headset, when one is there, is chosen as it
/// comes; the user can still pick another.
enum AudioRoute {
  speaker,
  earpiece,
  wired,
  bluetooth;

  bool get headset => this == wired || this == bluetooth;
}

/// Why the last call ended; each but [hungUp] is said once to the user.
enum CallEnd {
  hungUp,
  micDenied,
  micBlocked,

  /// Another app or the system holds the microphone.
  micBusy,
  unavailable,
  serverSignIn,
  provider,
  limit,
  voiceMode,
  serverSettings,
  notAllowed,
  network,
  connectionLost,
  phoneCall,
  signedOut,
  serverChanged,
  failed,
}

/// The one voice call of the app.
@freezed
abstract class CallState with _$CallState {
  const CallState._();

  const factory CallState({
    @Default(CallPhase.idle) CallPhase phase,
    @Default(CallActivity.listening) CallActivity activity,
    @Default(false) bool muted,

    /// Where the voice is heard now, and where it could be ([routes] is
    /// empty until the line is up).
    @Default(AudioRoute.speaker) AudioRoute route,
    @Default(<AudioRoute>[]) List<AudioRoute> routes,

    /// The system gave the microphone to another app (or a phone call).
    @Default(false) bool micSilenced,

    /// When the line first opened; kept through a reconnect (the timer).
    DateTime? liveSince,

    /// Why the last call ended, and a count that changes with each end, so
    /// the same reason twice is still said twice.
    CallEnd? ended,
    @Default(0) int endCount,

    /// The call page was open when the call ended, so it says why (and
    /// offers to call again); otherwise the app says it in a snack bar.
    @Default(false) bool endOnPage,
  }) = _CallState;

  bool get active => phase != CallPhase.idle;
}
