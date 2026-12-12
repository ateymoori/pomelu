import '../../../hermes/hermes_constants.dart';
import '../../../hermes/hermes_failure.dart';
import 'call_state.dart';

/// The Realtime provider refused the WebRTC offer with HTTP [status]
/// (null: no answer at all). Its body is never kept: it may echo the secret.
final class OfferFailure implements Exception {
  const OfferFailure([this.status]);

  final int? status;

  /// The ephemeral secret was refused (expired, used): a new session may
  /// still work.
  bool get secretRefused =>
      status == HermesHttpStatus.unauthorized ||
      status == HermesHttpStatus.forbidden;

  @override
  String toString() => 'OfferFailure(${status ?? 'no answer'})';
}

/// The microphone could not be opened, though the permission was given
/// (another app or the system holds it, or no microphone).
final class MicUnavailable implements Exception {
  const MicUnavailable();
}

/// Why a call ends after [error]: minting a session, dialling the provider,
/// or opening the microphone. Never the server's own words, which may name
/// paths or settings.
CallEnd callEndFor(Object error) => switch (error) {
  NotSupportedFailure() => CallEnd.unavailable,
  UnauthorizedFailure() || ForbiddenFailure() => CallEnd.notAllowed,
  NetworkFailure() => CallEnd.network,
  ServerFailure(:final httpStatus, :final data) => switch (httpStatus) {
    HermesHttpStatus.serviceUnavailable => CallEnd.serverSignIn,
    HermesHttpStatus.badGateway =>
      _mentionsLimit(data) ? CallEnd.limit : CallEnd.provider,
    HermesHttpStatus.tooManyRequests => CallEnd.limit,
    HermesHttpStatus.conflict => CallEnd.voiceMode,
    HermesHttpStatus.badRequest => CallEnd.serverSettings,
    _ => CallEnd.failed,
  },
  OfferFailure(:final status) => switch (status) {
    HermesHttpStatus.tooManyRequests => CallEnd.limit,
    null => CallEnd.network,
    _ => CallEnd.provider,
  },
  MicUnavailable() => CallEnd.micBusy,
  _ => CallEnd.failed,
};

/// Whether a Realtime `error` object (or a failed response's error) says
/// the subscription's or the key's limit is reached.
bool isVoiceLimit(Object? error) {
  if (error is! Map) return false;
  return _mentionsLimit('${error['code'] ?? ''} ${error['type'] ?? ''}');
}

/// The plugin's 502 carries the provider's refusal in `detail`.
bool _mentionsLimit(Object? data) {
  final text = (data is Map ? '${data['detail'] ?? ''}' : '${data ?? ''}')
      .toLowerCase();
  return text.contains('rate_limit') ||
      text.contains('rate limit') ||
      text.contains('quota') ||
      text.contains('usage_limit') ||
      text.contains('usage limit') ||
      text.contains('429');
}
