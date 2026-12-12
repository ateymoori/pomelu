// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'talk_capability.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the connected server's Hermes Talk plugin said; null when it said
/// nothing usable (no plugin, refused, timed out, a malformed answer).
///
/// Read once per gateway client (so again on a server switch), and again on
/// each reconnect, app resume and the sidebar's pull to refresh. Never
/// polled. On a platform without voice calls it asks nothing. A failed
/// network read or a server error (5xx) after a good answer keeps the good
/// one: a blip does not hide the button or end a call; a definite answer
/// (404, 401, 403, a bad answer) does.

@ProviderFor(TalkCapability)
final talkCapabilityProvider = TalkCapabilityProvider._();

/// What the connected server's Hermes Talk plugin said; null when it said
/// nothing usable (no plugin, refused, timed out, a malformed answer).
///
/// Read once per gateway client (so again on a server switch), and again on
/// each reconnect, app resume and the sidebar's pull to refresh. Never
/// polled. On a platform without voice calls it asks nothing. A failed
/// network read or a server error (5xx) after a good answer keeps the good
/// one: a blip does not hide the button or end a call; a definite answer
/// (404, 401, 403, a bad answer) does.
final class TalkCapabilityProvider
    extends $AsyncNotifierProvider<TalkCapability, TalkStatus?> {
  /// What the connected server's Hermes Talk plugin said; null when it said
  /// nothing usable (no plugin, refused, timed out, a malformed answer).
  ///
  /// Read once per gateway client (so again on a server switch), and again on
  /// each reconnect, app resume and the sidebar's pull to refresh. Never
  /// polled. On a platform without voice calls it asks nothing. A failed
  /// network read or a server error (5xx) after a good answer keeps the good
  /// one: a blip does not hide the button or end a call; a definite answer
  /// (404, 401, 403, a bad answer) does.
  TalkCapabilityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'talkCapabilityProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$talkCapabilityHash();

  @$internal
  @override
  TalkCapability create() => TalkCapability();
}

String _$talkCapabilityHash() => r'd0ea180cdbf42bad4c464adafe2e8b14bc2eaaf3';

/// What the connected server's Hermes Talk plugin said; null when it said
/// nothing usable (no plugin, refused, timed out, a malformed answer).
///
/// Read once per gateway client (so again on a server switch), and again on
/// each reconnect, app resume and the sidebar's pull to refresh. Never
/// polled. On a platform without voice calls it asks nothing. A failed
/// network read or a server error (5xx) after a good answer keeps the good
/// one: a blip does not hide the button or end a call; a definite answer
/// (404, 401, 403, a bad answer) does.

abstract class _$TalkCapability extends $AsyncNotifier<TalkStatus?> {
  FutureOr<TalkStatus?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<TalkStatus?>, TalkStatus?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<TalkStatus?>, TalkStatus?>,
              AsyncValue<TalkStatus?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The one flag behind every voice-call control: this phone can call, and
/// the connected server's Talk plugin is there, ready and in a mode the app
/// carries.

@ProviderFor(voiceCallAvailable)
final voiceCallAvailableProvider = VoiceCallAvailableProvider._();

/// The one flag behind every voice-call control: this phone can call, and
/// the connected server's Talk plugin is there, ready and in a mode the app
/// carries.

final class VoiceCallAvailableProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// The one flag behind every voice-call control: this phone can call, and
  /// the connected server's Talk plugin is there, ready and in a mode the app
  /// carries.
  VoiceCallAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceCallAvailableProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceCallAvailableHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return voiceCallAvailable(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$voiceCallAvailableHash() =>
    r'2517196526d863a186dd79144fc5a54fffa703c7';
