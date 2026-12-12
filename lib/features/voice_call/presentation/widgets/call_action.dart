import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/platform/app_settings.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/call_state.dart';
import '../talk_capability.dart';
import '../voice_call_controller.dart';

/// The chat header's voice call button: there only while the server's
/// Hermes Talk plugin can take a call (or one runs). It starts a call and
/// opens the call page, or goes back to the running call. It also says,
/// once, why a call ended.
class CallAction extends ConsumerWidget {
  const CallAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(voiceCallProvider.select((s) => s.endCount), (_, _) {
      final ended = ref.read(voiceCallProvider).ended;
      if (ended != null) _sayEnd(context, ended);
    });
    final available = ref.watch(voiceCallAvailableProvider);
    final active = ref.watch(voiceCallProvider.select((s) => s.active));
    if (!available && !active) return const SizedBox.shrink();
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.only(end: context.spacing.iconGap),
      child: AppIconButton(
        key: const Key('chat-top-call'),
        icon: active ? CupertinoIcons.waveform : CupertinoIcons.phone,
        tooltip: active ? l10n.callActionActive : l10n.callAction,
        badge: active,
        onPressed: () => openCall(context, ref),
      ),
    );
  }
}

/// Starts a call unless one runs, and shows the call page. The composer
/// gives up focus first, as for the bot's screen.
void openCall(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final call = ref.read(voiceCallProvider.notifier);
  if (!ref.read(voiceCallProvider).active) {
    unawaited(
      call.start((
        title: l10n.callNoticeTitle,
        body: l10n.callNoticeBody,
        hangUp: l10n.callHangUp,
      )),
    );
  }
  FocusManager.instance.primaryFocus?.unfocus();
  unawaited(GoRouter.of(context).push(Routes.call));
}

void _sayEnd(BuildContext context, CallEnd end) {
  final l10n = context.l10n;
  final text = callEndText(l10n, end);
  if (text == null) return;
  AppSnacks.of(context).show(
    text,
    action: end == CallEnd.micBlocked
        ? SnackBarAction(
            label: l10n.actionOpenSettings,
            onPressed: () => unawaited(openAppSettings()),
          )
        : null,
  );
}

/// What to tell the user about [end]; null for their own hang-up.
String? callEndText(AppLocalizations l10n, CallEnd end) => switch (end) {
  CallEnd.hungUp => null,
  CallEnd.micDenied => l10n.callEndMicDenied,
  CallEnd.micBlocked => l10n.callEndMicBlocked,
  CallEnd.micBusy => l10n.callEndMicBusy,
  CallEnd.unavailable => l10n.callEndUnavailable,
  CallEnd.serverSignIn => l10n.callEndServerSignIn,
  CallEnd.provider => l10n.callEndProvider,
  CallEnd.limit => l10n.callEndLimit,
  CallEnd.voiceMode => l10n.callEndVoiceMode,
  CallEnd.serverSettings => l10n.callEndServerSettings,
  CallEnd.notAllowed => l10n.callEndNotAllowed,
  CallEnd.network => l10n.callEndNetwork,
  CallEnd.connectionLost => l10n.callEndConnectionLost,
  CallEnd.phoneCall => l10n.callEndPhoneCall,
  CallEnd.signedOut => l10n.callEndSignedOut,
  CallEnd.serverChanged => l10n.callEndServerChanged,
  CallEnd.failed => l10n.callEndFailed,
};
