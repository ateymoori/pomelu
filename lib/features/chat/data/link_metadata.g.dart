// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'link_metadata.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The HTTP client of the link cards. Tests put a stub.

@ProviderFor(linkMetadataClient)
final linkMetadataClientProvider = LinkMetadataClientProvider._();

/// The HTTP client of the link cards. Tests put a stub.

final class LinkMetadataClientProvider
    extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// The HTTP client of the link cards. Tests put a stub.
  LinkMetadataClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'linkMetadataClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$linkMetadataClientHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return linkMetadataClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$linkMetadataClientHash() =>
    r'ff962ee31bdcf6ac9904733fa43b6a33c21eb295';

/// The title of a YouTube video, from its public oEmbed document [oEmbed]:
/// one small GET, no key, nothing else fetched. Null when it has none.
///
/// Kept for the life of the process; a failed one is kept for
/// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
/// card does not ask again on every token.

@ProviderFor(linkTitle)
final linkTitleProvider = LinkTitleFamily._();

/// The title of a YouTube video, from its public oEmbed document [oEmbed]:
/// one small GET, no key, nothing else fetched. Null when it has none.
///
/// Kept for the life of the process; a failed one is kept for
/// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
/// card does not ask again on every token.

final class LinkTitleProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The title of a YouTube video, from its public oEmbed document [oEmbed]:
  /// one small GET, no key, nothing else fetched. Null when it has none.
  ///
  /// Kept for the life of the process; a failed one is kept for
  /// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
  /// card does not ask again on every token.
  LinkTitleProvider._({
    required LinkTitleFamily super.from,
    required Uri super.argument,
  }) : super(
         retry: null,
         name: r'linkTitleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$linkTitleHash();

  @override
  String toString() {
    return r'linkTitleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as Uri;
    return linkTitle(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LinkTitleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$linkTitleHash() => r'fbe339e01fcf1d81134b5a0d278f659f7cf6b83b';

/// The title of a YouTube video, from its public oEmbed document [oEmbed]:
/// one small GET, no key, nothing else fetched. Null when it has none.
///
/// Kept for the life of the process; a failed one is kept for
/// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
/// card does not ask again on every token.

final class LinkTitleFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, Uri> {
  LinkTitleFamily._()
    : super(
        retry: null,
        name: r'linkTitleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The title of a YouTube video, from its public oEmbed document [oEmbed]:
  /// one small GET, no key, nothing else fetched. Null when it has none.
  ///
  /// Kept for the life of the process; a failed one is kept for
  /// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
  /// card does not ask again on every token.

  LinkTitleProvider call(Uri oEmbed) =>
      LinkTitleProvider._(argument: oEmbed, from: this);

  @override
  String toString() => r'linkTitleProvider';
}

/// The card of a web [page]: its `<head>` read (up to
/// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
/// no tags or will not answer (a bot wall, a timeout). Kept like
/// [linkTitle].

@ProviderFor(linkPreview)
final linkPreviewProvider = LinkPreviewFamily._();

/// The card of a web [page]: its `<head>` read (up to
/// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
/// no tags or will not answer (a bot wall, a timeout). Kept like
/// [linkTitle].

final class LinkPreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<LinkPreview?>,
          LinkPreview?,
          FutureOr<LinkPreview?>
        >
    with $FutureModifier<LinkPreview?>, $FutureProvider<LinkPreview?> {
  /// The card of a web [page]: its `<head>` read (up to
  /// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
  /// no tags or will not answer (a bot wall, a timeout). Kept like
  /// [linkTitle].
  LinkPreviewProvider._({
    required LinkPreviewFamily super.from,
    required Uri super.argument,
  }) : super(
         retry: null,
         name: r'linkPreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$linkPreviewHash();

  @override
  String toString() {
    return r'linkPreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LinkPreview?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LinkPreview?> create(Ref ref) {
    final argument = this.argument as Uri;
    return linkPreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LinkPreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$linkPreviewHash() => r'65629b47e2103605e7ee7d20f2e754e203660aa7';

/// The card of a web [page]: its `<head>` read (up to
/// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
/// no tags or will not answer (a bot wall, a timeout). Kept like
/// [linkTitle].

final class LinkPreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LinkPreview?>, Uri> {
  LinkPreviewFamily._()
    : super(
        retry: null,
        name: r'linkPreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The card of a web [page]: its `<head>` read (up to
  /// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
  /// no tags or will not answer (a bot wall, a timeout). Kept like
  /// [linkTitle].

  LinkPreviewProvider call(Uri page) =>
      LinkPreviewProvider._(argument: page, from: this);

  @override
  String toString() => r'linkPreviewProvider';
}
