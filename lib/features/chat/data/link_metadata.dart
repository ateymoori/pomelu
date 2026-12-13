import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show immutable, visibleForTesting;
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/utils/app_logger.dart';

part 'link_metadata.g.dart';

/// The HTTP client of the link cards. Tests put a stub.
@Riverpod(keepAlive: true)
Dio linkMetadataClient(Ref ref) => Dio(
  BaseOptions(
    connectTimeout: AppConfig.linkTitleTimeout,
    receiveTimeout: AppConfig.linkTitleTimeout,
    responseType: ResponseType.plain,
  ),
);

/// The title of a YouTube video, from its public oEmbed document [oEmbed]:
/// one small GET, no key, nothing else fetched. Null when it has none.
///
/// Kept for the life of the process; a failed one is kept for
/// [AppConfig.linkTitleRetryAfter], so a streaming reply that rebuilds its
/// card does not ask again on every token.
@riverpod
Future<String?> linkTitle(Ref ref, Uri oEmbed) async {
  final keep = ref.keepAlive();
  try {
    final body =
        (await ref.watch(linkMetadataClientProvider).getUri<String>(oEmbed))
            .data ??
        '';
    final json = body.isEmpty ? null : jsonDecode(body);
    final title = json is Map<String, dynamic> ? json['title'] : null;
    return title is String && title.trim().isNotEmpty ? title.trim() : null;
  } on Object catch (e) {
    log.d('link title lookup failed: $oEmbed', error: e);
    final retry = Timer(AppConfig.linkTitleRetryAfter, keep.close);
    ref.onDispose(retry.cancel);
    return null;
  }
}

/// What a web page says about itself for a card: the Open Graph (or
/// Twitter) title and picture.
@immutable
class LinkPreview {
  const LinkPreview({this.title, this.image});

  final String? title;

  /// An absolute http(s) picture.
  final Uri? image;

  /// The tags of [head], with relative pictures resolved against [page];
  /// null when it has neither a title nor a picture.
  @visibleForTesting
  static LinkPreview? parse(String head, Uri page) {
    final doc = html.parse(head);
    String? meta(String key) {
      final tag = doc.querySelector('meta[property="$key"], meta[name="$key"]');
      final value = tag?.attributes['content']?.trim() ?? '';
      return value.isEmpty ? null : value;
    }

    final title =
        meta('og:title') ??
        meta('twitter:title') ??
        _text(doc.querySelector('title'));
    final src =
        meta('og:image:secure_url') ??
        meta('og:image') ??
        meta('twitter:image');
    final image = src == null ? null : Uri.tryParse(src);
    final resolved = image == null ? null : page.resolveUri(image);
    final picture =
        resolved != null &&
            (resolved.isScheme('http') || resolved.isScheme('https'))
        ? resolved
        : null;
    if (title == null && picture == null) return null;
    return LinkPreview(title: title, image: picture);
  }

  static String? _text(Element? e) {
    final t = e?.text.trim() ?? '';
    return t.isEmpty ? null : t;
  }
}

/// The card of a web [page]: its `<head>` read (up to
/// [AppConfig.linkPreviewMaxBytes]), nothing else. Null when the page has
/// no tags or will not answer (a bot wall, a timeout). Kept like
/// [linkTitle].
@riverpod
Future<LinkPreview?> linkPreview(Ref ref, Uri page) async {
  final keep = ref.keepAlive();
  try {
    final res = await ref
        .watch(linkMetadataClientProvider)
        .getUri<ResponseBody>(
          page,
          options: Options(
            responseType: ResponseType.stream,
            headers: {'accept': 'text/html'},
          ),
        );
    final body = res.data;
    final type = res.headers.value(Headers.contentTypeHeader) ?? '';
    if (body == null || !type.contains('html')) return null;
    return LinkPreview.parse(await _head(body.stream), res.realUri);
  } on Object catch (e) {
    log.d('link preview failed: $page', error: e);
    final retry = Timer(AppConfig.linkTitleRetryAfter, keep.close);
    ref.onDispose(retry.cancel);
    return null;
  }
}

/// The page up to the end of its `<head>`; leaving the loop cancels the
/// rest of the download.
Future<String> _head(Stream<Uint8List> stream) async {
  final bytes = BytesBuilder(copy: false);
  final end = RegExp('</head>', caseSensitive: false);
  var tail = '';
  await for (final chunk in stream) {
    bytes.add(chunk);
    // The new bytes plus the last few: `</head>` may straddle two chunks.
    final seen = tail + latin1.decode(chunk, allowInvalid: true);
    if (end.hasMatch(seen) || bytes.length >= AppConfig.linkPreviewMaxBytes) {
      break;
    }
    tail = seen.substring(seen.length < 8 ? 0 : seen.length - 8);
  }
  return utf8.decode(bytes.takeBytes(), allowMalformed: true);
}
