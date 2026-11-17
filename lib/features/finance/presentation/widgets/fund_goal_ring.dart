import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// A progress ring around [child] (the pot's emoji): a `surfaceAlt` track
/// with an `accent` arc starting at 12 o'clock. [progress] is clamped to
/// 0..1; the arc sweeps from empty on first show and to each new value in
/// `durationSlow`, or jumps there when the platform asks for reduced
/// motion.
class FundGoalRing extends StatelessWidget {
  const FundGoalRing({
    super.key,
    required this.progress,
    required this.size,
    required this.strokeWidth,
    required this.child,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.isNaN ? 0 : progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: clamped),
        duration: context.motion(AppMotion.durationSlow),
        curve: AppMotion.easeStandard,
        builder: (BuildContext context, double value, Widget? child) =>
            CustomPaint(
              key: const Key('fundGoalRingPaint'),
              painter: FundGoalRingPainter(
                progress: value,
                track: context.colors.surfaceAlt,
                fill: context.colors.accent,
                strokeWidth: strokeWidth,
              ),
              child: child,
            ),
        child: Center(child: child),
      ),
    );
  }
}

/// Paints the ring of [FundGoalRing].
class FundGoalRingPainter extends CustomPainter {
  const FundGoalRingPainter({
    required this.progress,
    required this.track,
    required this.fill,
    required this.strokeWidth,
  });

  final double progress;
  final Color track;
  final Color fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect =
        Offset(strokeWidth / 2, strokeWidth / 2) &
        Size(size.width - strokeWidth, size.height - strokeWidth);
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint);
    if (progress <= 0) return;
    paint.color = fill;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint);
  }

  @override
  bool shouldRepaint(FundGoalRingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.fill != fill ||
      old.strokeWidth != strokeWidth;
}
