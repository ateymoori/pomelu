import 'package:flutter/widgets.dart';

import '../../hermes/hermes_constants.dart';
import '../../hermes/hermes_failure.dart';
import '../../l10n/generated/app_localizations.dart';
import 'l10n_ext.dart';

/// The user's sentence for anything caught: [failureTextFor] in [context].
String failureText(BuildContext context, Object error) =>
    failureTextFor(context.l10n, error);

/// The user's sentence for anything caught. A typed [HermesFailure] has its
/// own, a gateway's reason code (`not_found`) a sentence of its own; anything
/// else is `errorUnknown`, so no raw exception or code reaches the screen.
/// The callers log the failure itself.
String failureTextFor(AppLocalizations l10n, Object error) => switch (error) {
  NetworkFailure() => l10n.errorNetwork,
  UnauthorizedFailure() => l10n.errorUnauthorized,
  HostRefusedFailure() => l10n.errorHostRefused,
  ForbiddenFailure() => l10n.errorForbidden,
  NotSupportedFailure() => l10n.errorNotSupported,
  GatewayTooOldFailure(:final version, :final minimum) =>
    l10n.errorGatewayTooOld(version, minimum),
  ProtocolFailure() => l10n.errorProtocol,
  SessionBusyFailure(:final openElsewhere) =>
    openElsewhere ? l10n.errorChatOpenElsewhere : l10n.errorGatewayFull,
  ServerFailure(:final rpcCode)
      when rpcCode == HermesProtocol.errMethodNotFound =>
    l10n.errorNotSupported,
  ServerFailure(:final message) when _reasonCode.hasMatch(message.trim()) =>
    _refusal(l10n, message.trim()),
  ServerFailure(:final message) when message.trim().isNotEmpty =>
    l10n.errorServer(message),
  _ => l10n.errorUnknown,
};

/// A machine reason (`session_busy`), not a sentence.
final _reasonCode = RegExp(r'^[a-z]+(_[a-z]+)*$');

String _refusal(AppLocalizations l10n, String code) => switch (code) {
  HermesProtocol.refusedNotFound => l10n.errorRefusedNotFound,
  HermesProtocol.refusedBusy => l10n.errorRefusedBusy,
  HermesProtocol.refusedDenied => l10n.errorForbidden,
  _ when HermesProtocol.refusedChanged.contains(code) =>
    l10n.errorRefusedChanged,
  _ when HermesProtocol.refusedRestarting.contains(code) =>
    l10n.errorRefusedRestarting,
  _ => l10n.errorRefused,
};

/// Whether a Retry could cure [error]: not a missing route, not an old
/// gateway.
bool failureIsRetryable(Object error) =>
    error is! NotSupportedFailure && error is! GatewayTooOldFailure;
