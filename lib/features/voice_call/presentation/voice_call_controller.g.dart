// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_call_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's one voice call with the server's Hermes Talk plugin.
///
/// A call: microphone permission, the foreground service, a fresh session
/// (`POST session`; a secret is never reused), the WebRTC line, then the
/// Talk protocol on its events. A dropped line is dialled again with a
/// fresh session, retried while the network is still down for a short
/// window; a second drop in a row ends the call. A server switch, a
/// sign-out, the plugin going away, a phone call or the provider's limit
/// end it, each with one reason ([CallState.ended]). Kept alive (and
/// watched at the app's root, so never paused), so a rotation or a fold
/// changes nothing.

@ProviderFor(VoiceCall)
final voiceCallProvider = VoiceCallProvider._();

/// The app's one voice call with the server's Hermes Talk plugin.
///
/// A call: microphone permission, the foreground service, a fresh session
/// (`POST session`; a secret is never reused), the WebRTC line, then the
/// Talk protocol on its events. A dropped line is dialled again with a
/// fresh session, retried while the network is still down for a short
/// window; a second drop in a row ends the call. A server switch, a
/// sign-out, the plugin going away, a phone call or the provider's limit
/// end it, each with one reason ([CallState.ended]). Kept alive (and
/// watched at the app's root, so never paused), so a rotation or a fold
/// changes nothing.
final class VoiceCallProvider extends $NotifierProvider<VoiceCall, CallState> {
  /// The app's one voice call with the server's Hermes Talk plugin.
  ///
  /// A call: microphone permission, the foreground service, a fresh session
  /// (`POST session`; a secret is never reused), the WebRTC line, then the
  /// Talk protocol on its events. A dropped line is dialled again with a
  /// fresh session, retried while the network is still down for a short
  /// window; a second drop in a row ends the call. A server switch, a
  /// sign-out, the plugin going away, a phone call or the provider's limit
  /// end it, each with one reason ([CallState.ended]). Kept alive (and
  /// watched at the app's root, so never paused), so a rotation or a fold
  /// changes nothing.
  VoiceCallProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceCallProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceCallHash();

  @$internal
  @override
  VoiceCall create() => VoiceCall();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CallState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CallState>(value),
    );
  }
}

String _$voiceCallHash() => r'e97dcf65c95e3f89bfbfc1b961824785ddfcb378';

/// The app's one voice call with the server's Hermes Talk plugin.
///
/// A call: microphone permission, the foreground service, a fresh session
/// (`POST session`; a secret is never reused), the WebRTC line, then the
/// Talk protocol on its events. A dropped line is dialled again with a
/// fresh session, retried while the network is still down for a short
/// window; a second drop in a row ends the call. A server switch, a
/// sign-out, the plugin going away, a phone call or the provider's limit
/// end it, each with one reason ([CallState.ended]). Kept alive (and
/// watched at the app's root, so never paused), so a rotation or a fold
/// changes nothing.

abstract class _$VoiceCall extends $Notifier<CallState> {
  CallState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CallState, CallState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CallState, CallState>,
              CallState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
