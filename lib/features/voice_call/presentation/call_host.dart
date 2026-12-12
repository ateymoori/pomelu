import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/routes.dart';
import '../../../core/platform/app_settings.dart';
import '../../../core/ui/ui.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/call_platform.dart';
import '../domain/call_state.dart';
import 'voice_call_controller.dart';

/// The voice call's place at the app's root, around every page.
///
/// It keeps the call awake (a provider watched only by covered pages is
/// paused, and would miss a sign-out made in Settings), says why a call
/// ended when no call page was there to say it, and opens the call page
/// when its notification row is tapped.
class CallHost extends ConsumerStatefulWidget {
  const CallHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<CallHost> createState() => _CallHostState();
}

class _CallHostState extends ConsumerState<CallHost> {
  StreamSubscription<CallSignal>? _signals;

  @override
  void initState() {
    super.initState();
    _signals = ref.read(callPlatformProvider).signals.listen((signal) {
      if (signal is CallPageWanted) _openPage();
    });
  }

  @override
  void dispose() {
    unawaited(_signals?.cancel());
    super.dispose();
  }

  void _openPage() {
    if (!ref.read(voiceCallProvider).active) return;
    final router = ref.read(appRouterProvider);
    final here = router.routerDelegate.currentConfiguration.uri.path;
    if (here != Routes.call) openFromOutside(router, Routes.call);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(voiceCallProvider.select((s) => s.endCount), (_, _) {
      final call = ref.read(voiceCallProvider);
      final end = call.ended;
      if (end == null || call.endOnPage) return;
      // Not inside the notification: a snack bar is a new frame's work.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _say(end);
      });
    });
    return widget.child;
  }

  void _say(CallEnd end) {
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
