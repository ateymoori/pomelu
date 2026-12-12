import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/call_platform.dart';
import '../talk_capability.dart';
import '../voice_call_controller.dart';

/// The chat header's voice call button: there only while the server's
/// Hermes Talk plugin can take a call (or one runs). It starts a call and
/// opens the call page; while a call runs it is filled, and goes back to
/// it.
class CallAction extends ConsumerWidget {
  const CallAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        filled: active,
        onPressed: () => openCall(context, ref),
      ),
    );
  }
}

/// Starts a call unless one runs, and shows the call page. The composer
/// gives up focus first, as for the bot's screen.
void openCall(BuildContext context, WidgetRef ref) {
  final call = ref.read(voiceCallProvider.notifier);
  if (!ref.read(voiceCallProvider).active) {
    // A page that could only close again at once is not opened.
    if (!call.canStart()) return;
    unawaited(HapticFeedback.mediumImpact());
    unawaited(call.start(callNotice(context.l10n)));
  }
  FocusManager.instance.primaryFocus?.unfocus();
  unawaited(GoRouter.of(context).push(Routes.call));
}

/// The words of the call's notification row.
CallNotice callNotice(AppLocalizations l10n) => (
  title: l10n.callNoticeTitle,
  body: l10n.callNoticeBody,
  hangUp: l10n.callHangUp,
);
