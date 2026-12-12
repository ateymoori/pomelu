import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/navigation/leave_page.dart';
import '../../../core/platform/app_settings.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../connection/presentation/connection_providers.dart';
import '../data/realtime_link.dart';
import '../domain/call_state.dart';
import 'call_host.dart';
import 'voice_call_controller.dart';
import 'widgets/call_action.dart';
import 'widgets/call_control.dart';
import 'widgets/call_orb.dart';
import 'widgets/call_route_button.dart';

/// The voice call, full screen: the orb (what the voice does, how loud),
/// the server it goes to, the status and time, and mute, audio route and
/// end. Closing the page leaves the call running (the chat header's button
/// comes back to it). When the call ends the page says so: after the
/// user's own hang-up it closes a moment later; after any other end it
/// stays with the reason, and offers to call again or open settings.
/// All call state is in [voiceCallProvider], so a rotation or a fold
/// rebuilds the page and nothing else.
class CallPage extends ConsumerStatefulWidget {
  const CallPage({super.key});

  @override
  ConsumerState<CallPage> createState() => _CallPageState();
}

class _CallPageState extends ConsumerState<CallPage> {
  late final VoiceCall _call = ref.read(voiceCallProvider.notifier);
  late final AppLifecycleListener _life;
  final _level = ValueNotifier<double>(0);
  StreamSubscription<CallLevels>? _levels;
  Timer? _hold;
  DateTime? _endedAt;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _call.pageShown(shown: true);
    _life = AppLifecycleListener(onStateChange: (_) => _syncLevels());
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncLevels());
  }

  @override
  void dispose() {
    _call.pageShown(shown: false);
    _hold?.cancel();
    unawaited(_levels?.cancel());
    _life.dispose();
    _level.dispose();
    super.dispose();
  }

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Only this page, and only while no call came back to it.
      if (!mounted || ref.read(voiceCallProvider).active) {
        _leaving = false;
        return;
      }
      if (ModalRoute.of(context)?.isCurrent ?? false) leavePage(context);
    });
    // From a timer, with nothing moving on the page (reduced motion), no
    // frame would come to run it.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// Audio levels are read only while the orb can use them: a live line,
  /// the app on screen, motion allowed.
  void _syncLevels() {
    if (!mounted) return;
    final call = ref.read(voiceCallProvider);
    final want =
        call.phase == CallPhase.live &&
        !context.reduceMotion &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (want && _levels == null) {
      _levels = _call.levels().listen((l) {
        final now = ref.read(voiceCallProvider);
        _level.value = switch (now.activity) {
          CallActivity.speaking => l.voice,
          CallActivity.listening when !now.muted => l.mine,
          _ => 0,
        };
      });
    } else if (!want && _levels != null) {
      unawaited(_levels!.cancel());
      _levels = null;
      _level.value = 0;
    }
  }

  void _onEnded(CallState call) {
    _endedAt = DateTime.now();
    _syncLevels();
    if (call.ended == CallEnd.hungUp) {
      _hold = Timer(context.motion.callEndHold, _leave);
    }
  }

  void _callAgain() {
    _hold?.cancel();
    _endedAt = null;
    unawaited(HapticFeedback.mediumImpact());
    unawaited(_call.start(callNotice(context.l10n)));
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(voiceCallProvider);
    ref
      ..listen(voiceCallProvider.select((s) => s.phase), (_, _) {
        _syncLevels();
      })
      ..listen(voiceCallProvider.select((s) => s.active), (was, now) {
        if (was == true && !now) _onEnded(ref.read(voiceCallProvider));
        if (now) _hold?.cancel();
      });
    // Brought back with no call (restored after the app was gone).
    if (!call.active && _endedAt == null) _leave();
    final spacing = context.spacing;
    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyM): _call.toggleMute,
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              leavePage(context),
        },
        child: Focus(
          autofocus: true,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(spacing.gutter),
              child: LayoutBuilder(
                builder: (context, box) => _layout(context, call, box),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _layout(BuildContext context, CallState call, BoxConstraints box) {
    final spacing = context.spacing;
    final compact = box.maxHeight < spacing.callCompactHeight;
    final wide = MediaQuery.sizeOf(context).width >= spacing.callOrbWideMin;
    final orb = (wide ? spacing.callOrbWide : spacing.callOrb).clamp(
      0.0,
      box.maxHeight * (compact ? 0.6 : 0.42),
    );
    final leave = Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppIconButton(
        key: const Key('call-leave'),
        icon: CupertinoIcons.chevron_down,
        tooltip: context.l10n.callLeave,
        onPressed: () => leavePage(context),
      ),
    );
    final hero = _Hero(call: call, orb: orb, level: _level, endedAt: _endedAt);
    final controls = _Controls(call: call, onCallAgain: _callAgain);
    if (compact) {
      return Column(
        children: [
          leave,
          Expanded(
            child: Row(
              children: [
                Expanded(child: Center(child: hero)),
                Expanded(child: Center(child: controls)),
              ],
            ),
          ),
        ],
      );
    }
    return Column(
      children: [
        leave,
        const Spacer(),
        hero,
        const Spacer(),
        controls,
        SizedBox(height: spacing.xl),
      ],
    );
  }
}

/// The orb, the title, the server, and the status with the call's time.
class _Hero extends ConsumerWidget {
  const _Hero({
    required this.call,
    required this.orb,
    required this.level,
    required this.endedAt,
  });

  final CallState call;
  final double orb;
  final ValueNotifier<double> level;
  final DateTime? endedAt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final host = ref.watch(gatewayConfigProvider.select((c) => c?.uri?.host));
    final ended = !call.active;
    final since = call.liveSince;
    final status = ended ? _endText(context, call) : _status(context, call);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CallOrb(
          mode: _mode(call),
          level: level,
          size: orb,
          muted: call.muted,
          warning: call.micSilenced && !ended,
        ),
        SizedBox(height: spacing.lg),
        Text(l10n.callTitle, style: text.headlineSmall),
        if (host != null && host.isNotEmpty) ...[
          SizedBox(height: spacing.xxs),
          Text(
            host,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodySmall?.copyWith(color: colors.textTertiary),
          ),
        ],
        SizedBox(height: spacing.sm),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                status,
                key: const Key('call-status'),
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: colors.textSecondary),
              ),
            ),
            if (since != null && (!ended || call.ended == CallEnd.hungUp))
              _Elapsed(since: since, until: endedAt),
          ],
        ),
        if (call.micSilenced && !ended) ...[
          SizedBox(height: spacing.md),
          _Notice(text: l10n.callMicSilenced),
        ],
      ],
    );
  }

  static OrbMode _mode(CallState call) => switch (call.phase) {
    CallPhase.idle => OrbMode.ended,
    CallPhase.starting ||
    CallPhase.connecting ||
    CallPhase.reconnecting => OrbMode.connecting,
    CallPhase.live => switch (call.activity) {
      CallActivity.listening => OrbMode.listening,
      CallActivity.thinking => OrbMode.thinking,
      CallActivity.speaking => OrbMode.speaking,
      CallActivity.working => OrbMode.working,
    },
  };

  static String _status(BuildContext context, CallState call) {
    final l10n = context.l10n;
    return switch (call.phase) {
      CallPhase.idle ||
      CallPhase.starting ||
      CallPhase.connecting => l10n.callConnecting,
      CallPhase.reconnecting => l10n.callReconnecting,
      CallPhase.live
          when call.muted && call.activity == CallActivity.listening =>
        l10n.callMuted,
      CallPhase.live => switch (call.activity) {
        CallActivity.listening => l10n.callListening,
        CallActivity.thinking => l10n.callThinking,
        CallActivity.speaking => l10n.callSpeaking,
        CallActivity.working => l10n.callWorking,
      },
    };
  }

  static String _endText(BuildContext context, CallState call) {
    final end = call.ended;
    final l10n = context.l10n;
    return (end == null ? null : callEndText(l10n, end)) ?? l10n.callEnded;
  }
}

/// " · 2:14", ticking each second; frozen at [until] once the call ended.
class _Elapsed extends StatefulWidget {
  const _Elapsed({required this.since, this.until});

  final DateTime since;
  final DateTime? until;

  @override
  State<_Elapsed> createState() => _ElapsedState();
}

class _ElapsedState extends State<_Elapsed> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    // An ended call's time stands still.
    _tick = Timer.periodic(AppConfig.callClockTick, (_) {
      if (widget.until == null) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = (widget.until ?? DateTime.now()).difference(widget.since);
    final s = d.inSeconds % 60;
    final m = d.inMinutes % 60;
    final two = s.toString().padLeft(2, '0');
    final time = d.inHours > 0
        ? '${d.inHours}:${m.toString().padLeft(2, '0')}:$two'
        : '$m:$two';
    final text = Theme.of(context).textTheme.bodyLarge;
    return Text(
      ' · $time',
      key: const Key('call-elapsed'),
      style: text?.copyWith(
        color: context.colors.textSecondary,
        fontFeatures: context.textScale.tabularFigures,
      ),
    );
  }
}

/// A short warning on a solid pill: the system took the microphone.
class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    return AppSurface(
      borderRadius: BorderRadius.circular(context.radii.pill),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.md,
        vertical: spacing.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_triangle_fill,
            size: spacing.lg,
            color: colors.warning,
          ),
          SizedBox(width: spacing.sm),
          Flexible(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

/// Mute, the audio route and end; once the call ended, close and call
/// again (or open the settings, when the microphone is blocked).
class _Controls extends ConsumerWidget {
  const _Controls({required this.call, required this.onCallAgain});

  final CallState call;
  final VoidCallback onCallAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(voiceCallProvider.notifier);
    final List<Widget> buttons;
    if (call.active) {
      buttons = [
        CallControl(
          key: const Key('call-mute'),
          icon: call.muted
              ? CupertinoIcons.mic_slash_fill
              : CupertinoIcons.mic_fill,
          label: l10n.callMute,
          selected: call.muted,
          onPressed: controller.toggleMute,
        ),
        CallControl(
          key: const Key('call-hang-up'),
          icon: CupertinoIcons.phone_down_fill,
          label: l10n.callHangUp,
          end: true,
          onPressed: controller.hangUp,
        ),
        CallRouteButton(call: call),
      ];
    } else if (call.ended == CallEnd.hungUp) {
      return SizedBox(height: context.spacing.callButton);
    } else {
      final blocked = call.ended == CallEnd.micBlocked;
      buttons = [
        CallControl(
          key: const Key('call-close'),
          icon: CupertinoIcons.xmark,
          label: l10n.actionClose,
          onPressed: () => leavePage(context),
        ),
        if (blocked)
          CallControl(
            key: const Key('call-settings'),
            icon: CupertinoIcons.gear_alt_fill,
            label: l10n.actionOpenSettings,
            selected: true,
            onPressed: () => unawaited(openAppSettings()),
          )
        else if (controller.canStart())
          CallControl(
            key: const Key('call-again'),
            icon: CupertinoIcons.phone_fill,
            label: l10n.callAgain,
            selected: true,
            onPressed: onCallAgain,
          ),
      ];
    }
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: context.spacing.callControlsWidth),
      child: Row(
        mainAxisAlignment: buttons.length > 2
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.spaceEvenly,
        children: [for (final b in buttons) Flexible(child: b)],
      ),
    );
  }
}
