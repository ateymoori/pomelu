import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/ui.dart';
import '../../../../core/utils/l10n_ext.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/call_state.dart';
import '../voice_call_controller.dart';
import 'call_control.dart';

/// Where the voice is heard. With only the phone's own speaker and
/// earpiece it switches between them (lit on the loudspeaker, as iOS
/// does); with a headset there it opens a menu of every route, the one in
/// use ticked.
class CallRouteButton extends ConsumerWidget {
  const CallRouteButton({required this.call, super.key});

  final CallState call;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(voiceCallProvider.notifier);
    final routes = call.routes;
    final route = call.route;
    final menu = routes.any((r) => r.headset);
    final VoidCallback? onPressed;
    if (menu) {
      onPressed = () => unawaited(_pick(context, controller));
    } else if (routes.length == 1) {
      // A tablet: the loudspeaker is all there is.
      onPressed = null;
    } else {
      onPressed = () => controller.useRoute(
        route == AudioRoute.speaker ? AudioRoute.earpiece : AudioRoute.speaker,
      );
    }
    return CallControl(
      key: const Key('call-route'),
      icon: routeIcon(route),
      label: routeName(l10n, route),
      selected: menu ? null : route == AudioRoute.speaker,
      onPressed: onPressed,
    );
  }

  Future<void> _pick(BuildContext context, VoiceCall controller) async {
    final l10n = context.l10n;
    final picked = await showAppMenu<AudioRoute>(
      context,
      title: l10n.callAudioMenu,
      items: [
        for (final r in call.routes)
          AppMenuItem(
            value: r,
            label: routeName(l10n, r),
            icon: r == call.route ? CupertinoIcons.checkmark : routeIcon(r),
          ),
      ],
    );
    if (picked != null) controller.useRoute(picked);
  }
}

IconData routeIcon(AudioRoute route) => switch (route) {
  AudioRoute.speaker => CupertinoIcons.speaker_3_fill,
  AudioRoute.earpiece => CupertinoIcons.phone_fill,
  AudioRoute.wired => CupertinoIcons.headphones,
  AudioRoute.bluetooth => CupertinoIcons.bluetooth,
};

String routeName(AppLocalizations l10n, AudioRoute route) => switch (route) {
  AudioRoute.speaker => l10n.callRouteSpeaker,
  AudioRoute.earpiece => l10n.callRouteEarpiece,
  AudioRoute.wired => l10n.callRouteHeadphones,
  AudioRoute.bluetooth => l10n.callRouteBluetooth,
};
