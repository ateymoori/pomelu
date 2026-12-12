// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_platform.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The platform's voice-call side, picked by [platformInfoProvider].

@ProviderFor(callPlatform)
final callPlatformProvider = CallPlatformProvider._();

/// The platform's voice-call side, picked by [platformInfoProvider].

final class CallPlatformProvider
    extends $FunctionalProvider<CallPlatform, CallPlatform, CallPlatform>
    with $Provider<CallPlatform> {
  /// The platform's voice-call side, picked by [platformInfoProvider].
  CallPlatformProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'callPlatformProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$callPlatformHash();

  @$internal
  @override
  $ProviderElement<CallPlatform> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CallPlatform create(Ref ref) {
    return callPlatform(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CallPlatform value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CallPlatform>(value),
    );
  }
}

String _$callPlatformHash() => r'f6ac253b3a45ebbfd51e269d7198e8e8279a9c42';
