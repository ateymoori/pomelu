import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/ui.dart';

/// One round control of the call page, its name under it, as on a phone's
/// call screen. A glass disc; [selected] (mute on, the loudspeaker) turns it
/// solid and light, as iOS does; [end] is the red end button. A tap gives a
/// light tick ([end]: a firmer one).
class CallControl extends StatelessWidget {
  const CallControl({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.selected,
    this.end = false,
  });

  final IconData icon;

  /// Shown under the disc, and the button's spoken name.
  final String label;

  /// Null disables it.
  final VoidCallback? onPressed;

  /// On or off, for a toggle (spoken as such); null for a plain button.
  final bool? selected;
  final bool end;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final surfaces = context.surfaces;
    final on = selected ?? false;
    final Color fill;
    final Color glyph;
    if (end) {
      (fill, glyph) = (colors.callEnd, colors.onCallEnd);
    } else if (on) {
      (fill, glyph) = (
        colors.textPrimary,
        Theme.of(context).scaffoldBackgroundColor,
      );
    } else {
      (fill, glyph) = (Colors.transparent, colors.textPrimary);
    }
    final tap = onPressed;
    final VoidCallback? press = tap == null
        ? null
        : () {
            unawaited(
              end
                  ? HapticFeedback.mediumImpact()
                  : HapticFeedback.selectionClick(),
            );
            tap();
          };
    Widget disc = IconButton(
      onPressed: press,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: fill,
        disabledBackgroundColor: fill,
        foregroundColor: glyph,
        disabledForegroundColor: glyph,
        shape: const CircleBorder(),
        fixedSize: Size.square(spacing.callButton),
        iconSize: spacing.callButton * 0.42,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
    if (!end && !on) {
      disc = AppGlass(shape: const CircleBorder(), child: disc);
    }
    return Semantics(
      button: true,
      enabled: press != null,
      onTap: press,
      toggled: selected,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: tap == null ? surfaces.disabledOpacity : 1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: context.motion.fast,
              child: KeyedSubtree(key: ValueKey((on, icon)), child: disc),
            ),
            SizedBox(height: spacing.sm),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
