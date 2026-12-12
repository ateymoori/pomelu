import 'package:freezed_annotation/freezed_annotation.dart';

part 'call_state.freezed.dart';

/// Where a voice call is. Only [idle] has no call.
enum CallPhase { idle, starting, connecting, live, reconnecting }

/// What the voice is doing while [CallPhase.live].
enum CallActivity { listening, thinking, speaking, working }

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

    /// Loudspeaker (a headset still wins); false is the earpiece.
    @Default(true) bool speaker,

    /// The system gave the microphone to another app (or a phone call).
    @Default(false) bool micSilenced,

    /// Why the last call ended, and a count that changes with each end, so
    /// the same reason twice is still said twice.
    CallEnd? ended,
    @Default(0) int endCount,
  }) = _CallState;

  bool get active => phase != CallPhase.idle;
}
