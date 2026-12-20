import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Progress track (`.track` in the previews): 8px, `surface-alt` track,
/// `accent` fill (or [color] when overridden), pill ends, value clamped to
/// 0..1. The fill grows to a new value in `duration-slow` with `ease-standard`.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color});

  final double value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.isNaN ? 0 : value.clamp(0.0, 1.0);
    final Color fillColor = color ?? context.colors.accent;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      // Full width even in a start-aligned column, so the track never
      // shrinks to the fill.
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.space2,
        child: ColoredBox(
          color: context.colors.surfaceAlt,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: clamped),
            duration: context.motion(AppMotion.durationSlow),
            curve: AppMotion.easeStandard,
            builder: (BuildContext context, double v, _) =>
                FractionallySizedBox(
                  key: const Key('appProgressFill'),
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: AnimatedContainer(
                    duration: context.motion(AppMotion.durationBase),
                    curve: AppMotion.easeStandard,
                    decoration: BoxDecoration(
                      color: fillColor,
                      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}
