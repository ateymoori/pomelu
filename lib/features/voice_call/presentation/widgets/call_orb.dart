import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';

/// What the orb shows: one look per moment of a call.
enum OrbMode {
  /// Dialling or dialling again: dim, an arc goes round.
  connecting,

  /// The voice waits: a slow breath, swelling with the user's voice.
  listening,

  /// The voice answers: rings go out, swelling with its sound.
  speaking,

  /// The voice thinks: an arc goes round the rim.
  thinking,

  /// Hermes runs a tool: two arcs go round.
  working,

  /// The call is over: still and grey.
  ended,
}

/// The voice call's living mark: a solid disc with a glyph, a soft halo,
/// and per [mode] a breath, rings or arcs, all on one slow cycle
/// (`motion.callCycle`). [level] (0–1, the loudness the mode listens to)
/// swells the halo, eased so the 10 Hz readings look smooth. Under reduced
/// motion it holds still: the glyph and the page's status say the rest.
/// Decorative for screen readers: the status line is the live region.
class CallOrb extends StatefulWidget {
  const CallOrb({
    required this.mode,
    required this.level,
    required this.size,
    super.key,
    this.muted = false,
    this.warning = false,
  });

  final OrbMode mode;
  final ValueListenable<double> level;
  final double size;

  /// The microphone is off: a slashed mic in the disc.
  final bool muted;

  /// The system took the microphone: a warning halo and glyph.
  final bool warning;

  @override
  State<CallOrb> createState() => _CallOrbState();
}

class _CallOrbState extends State<CallOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _cycle = AnimationController(vsync: this)
    ..addListener(_ease);

  /// The level shown, eased toward [CallOrb.level] once per frame.
  final _shown = ValueNotifier<double>(0);

  bool get _moving => widget.mode != OrbMode.ended && !context.reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cycle.duration = context.motion.callCycle;
    _sync();
  }

  @override
  void didUpdateWidget(CallOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mode != widget.mode) _sync();
  }

  void _sync() {
    if (_moving) {
      if (!_cycle.isAnimating) _cycle.repeat();
    } else {
      _cycle.stop();
      _shown.value = 0;
    }
  }

  Duration _lastTick = Duration.zero;

  /// Toward the level by the time since the last frame, so 60 and 120 Hz
  /// screens follow the voice alike.
  void _ease() {
    final now = _cycle.lastElapsedDuration ?? Duration.zero;
    final dt = now - _lastTick;
    _lastTick = now;
    // A new repeat starts its clock again.
    if (dt <= Duration.zero) return;
    final k =
        1 -
        math.exp(
          -dt.inMicroseconds / context.motion.callLevelEase.inMicroseconds,
        );
    _shown.value += (widget.level.value - _shown.value) * k;
  }

  @override
  void dispose() {
    _cycle.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ended = widget.mode == OrbMode.ended;
    final tint = widget.warning ? colors.warning : colors.accent;
    final disc = ended ? colors.textTertiary : tint;
    final glyph = switch (widget.mode) {
      _ when ended => CupertinoIcons.phone_down_fill,
      _ when widget.warning => CupertinoIcons.exclamationmark_triangle_fill,
      _ when widget.muted => CupertinoIcons.mic_slash_fill,
      OrbMode.thinking => CupertinoIcons.ellipsis,
      OrbMode.working => CupertinoIcons.gear_alt_fill,
      _ => CupertinoIcons.waveform,
    };
    final motion = context.motion;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _OrbPainter(
              cycle: _cycle,
              level: _shown,
              mode: widget.mode,
              tint: disc,
              halo: ended ? colors.track : tint,
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: motion.fast,
                switchInCurve: motion.enter,
                child: Icon(
                  glyph,
                  key: ValueKey(glyph),
                  size: widget.size * _OrbPainter.core * 0.8,
                  color: colors.onAccent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({
    required this.cycle,
    required this.level,
    required this.mode,
    required this.tint,
    required this.halo,
  }) : super(repaint: Listenable.merge([cycle, level]));

  /// The disc's radius, as a share of the box's side.
  static const double core = 0.27;

  final Animation<double> cycle;
  final ValueListenable<double> level;
  final OrbMode mode;
  final Color tint;
  final Color halo;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * core;
    final t = cycle.value;
    // Loudness is felt, not linear: the square root lifts quiet speech.
    final loud = math.sqrt(level.value.clamp(0, 1));
    final breath = mode == OrbMode.listening
        ? (math.sin(t * 2 * math.pi) + 1) / 2
        : 0.0;
    final dim = mode == OrbMode.connecting;

    // Halo: a soft disc that breathes and swells with the voice.
    final haloR = r * (1.25 + 0.06 * breath + 0.45 * loud);
    canvas.drawCircle(
      c,
      haloR,
      Paint()..color = halo.withValues(alpha: dim ? 0.08 : 0.16 + 0.1 * loud),
    );

    if (mode == OrbMode.speaking) {
      // Three rings going out, one after another.
      for (var i = 0; i < 3; i++) {
        final p = (t * 1.5 + i / 3) % 1;
        canvas.drawCircle(
          c,
          r * (1.05 + 0.8 * p),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.035
            ..color = tint.withValues(alpha: (1 - p) * (0.35 + 0.4 * loud)),
        );
      }
    }

    if (mode case OrbMode.thinking || OrbMode.working || OrbMode.connecting) {
      final arcs = mode == OrbMode.working ? 2 : 1;
      final rect = Rect.fromCircle(center: c, radius: r * 1.42);
      final stroke = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.06
        ..color = tint.withValues(alpha: dim ? 0.5 : 0.85);
      for (var i = 0; i < arcs; i++) {
        final start = (t + i / arcs) * 2 * math.pi - math.pi / 2;
        canvas.drawArc(rect, start, math.pi * 0.45, false, stroke);
      }
    }

    // The disc itself, a touch larger with the voice.
    canvas.drawCircle(
      c,
      r * (1 + 0.05 * loud),
      Paint()..color = tint.withValues(alpha: dim ? 0.45 : 1),
    );
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.mode != mode || old.tint != tint || old.halo != halo;
}
