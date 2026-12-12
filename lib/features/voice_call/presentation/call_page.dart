import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/leave_page.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../../core/utils/l10n_ext.dart';
import '../domain/call_state.dart';
import 'voice_call_controller.dart';

/// The voice call, full screen: what the voice does now, mute, speaker or
/// earpiece, end. Closing the page leaves the call running (the chat
/// header's button comes back to it); the page closes itself when the call
/// ends. All state is in [voiceCallProvider], so a rotation or a fold
/// rebuilds the page and nothing else.
class CallPage extends ConsumerStatefulWidget {
  const CallPage({super.key});

  @override
  ConsumerState<CallPage> createState() => _CallPageState();
}

class _CallPageState extends ConsumerState<CallPage> {
  bool _leaving = false;

  void _leave() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) leavePage(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final call = ref.watch(voiceCallProvider);
    if (!call.active) _leave();
    final controller = ref.read(voiceCallProvider.notifier);
    final l10n = context.l10n;
    final spacing = context.spacing;
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final silenced = call.micSilenced;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(spacing.gutter),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppIconButton(
                  key: const Key('call-leave'),
                  icon: CupertinoIcons.chevron_down,
                  tooltip: l10n.callLeave,
                  onPressed: () => leavePage(context),
                ),
              ),
              const Spacer(),
              PulseFade(
                enabled: call.activity == CallActivity.speaking,
                child: SizedBox.square(
                  dimension: spacing.callMark,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: colors.accentSoft,
                      shape: const CircleBorder(),
                    ),
                    child: Icon(
                      CupertinoIcons.waveform,
                      size: spacing.callMark / 2,
                      color: colors.accent,
                    ),
                  ),
                ),
              ),
              SizedBox(height: spacing.xl),
              Text(l10n.callTitle, style: text.headlineSmall),
              SizedBox(height: spacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(
                  silenced ? l10n.callMicSilenced : _status(context, call),
                  key: const Key('call-status'),
                  textAlign: TextAlign.center,
                  style: text.bodyLarge?.copyWith(
                    color: silenced ? colors.warning : colors.textSecondary,
                  ),
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AppIconButton(
                    key: const Key('call-mute'),
                    icon: call.muted
                        ? CupertinoIcons.mic_slash_fill
                        : CupertinoIcons.mic,
                    tooltip: call.muted ? l10n.callUnmute : l10n.callMute,
                    filled: call.muted,
                    onPressed: controller.toggleMute,
                  ),
                  IconButton.filled(
                    key: const Key('call-hang-up'),
                    tooltip: l10n.callHangUp,
                    onPressed: controller.hangUp,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.danger,
                      foregroundColor: colors.onDanger,
                      fixedSize: Size.square(spacing.callButton),
                    ),
                    icon: const Icon(CupertinoIcons.phone_down_fill),
                  ),
                  AppIconButton(
                    key: const Key('call-speaker'),
                    icon: call.speaker
                        ? CupertinoIcons.speaker_2_fill
                        : CupertinoIcons.ear,
                    tooltip: call.speaker
                        ? l10n.callUseEarpiece
                        : l10n.callUseSpeaker,
                    onPressed: controller.toggleSpeaker,
                  ),
                ],
              ),
              SizedBox(height: spacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  String _status(BuildContext context, CallState call) {
    final l10n = context.l10n;
    return switch (call.phase) {
      CallPhase.idle || CallPhase.starting || CallPhase.connecting =>
        l10n.callConnecting,
      CallPhase.reconnecting => l10n.callReconnecting,
      CallPhase.live => switch (call.activity) {
        CallActivity.listening => l10n.callListening,
        CallActivity.thinking => l10n.callThinking,
        CallActivity.speaking => l10n.callSpeaking,
        CallActivity.working => l10n.callWorking,
      },
    };
  }
}
