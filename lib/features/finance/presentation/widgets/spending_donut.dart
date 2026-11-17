import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// A donut of category shares, drawn with a [CustomPainter]. The ring
/// sweeps in once (`duration-slow`, `ease-standard`) and again whenever
/// [animationKey] changes (a new month); with Reduce Motion it is drawn
/// complete. [amounts] are the slice sizes in order, [colors] their fills.
/// [semanticsLabel] is the one description a screen reader gets.
class SpendingDonut extends StatelessWidget {
  const SpendingDonut({
    super.key,
    required this.amounts,
    required this.colors,
    required this.trackColor,
    required this.semanticsLabel,
    required this.animationKey,
    this.size = 176,
    this.thickness = 18,
  });

  final List<int> amounts;
  final List<Color> colors;
  final Color trackColor;
  final String semanticsLabel;
  final Object animationKey;
  final double size;
  final double thickness;

  @override
  Widget build(BuildContext context) {
    final Duration duration = context.motion(AppMotion.durationSlow);
    return Semantics(
      label: semanticsLabel,
      image: true,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey<Object>(animationKey),
        tween: Tween<double>(begin: duration == Duration.zero ? 1 : 0, end: 1),
        duration: duration,
        curve: AppMotion.easeStandard,
        builder: (BuildContext context, double progress, Widget? _) {
          return CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(
              amounts: amounts,
              colors: colors,
              trackColor: trackColor,
              thickness: thickness,
              progress: progress,
            ),
          );
        },
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.amounts,
    required this.colors,
    required this.trackColor,
    required this.thickness,
    required this.progress,
  });

  final List<int> amounts;
  final List<Color> colors;
  final Color trackColor;
  final double thickness;
  final double progress;

  /// The gap between slices, in radians.
  static const double _gap = 0.035;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(
      thickness / 2,
      thickness / 2,
      size.width - thickness,
      size.height - thickness,
    );
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness
      ..color = trackColor;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    final int total = amounts.fold<int>(0, (int s, int a) => s + a);
    if (total <= 0) return;
    final bool single = amounts.where((int a) => a > 0).length == 1;
    final double gap = single ? 0 : _gap;
    final double sweepLimit = math.pi * 2 * progress;
    double start = -math.pi / 2;
    double drawn = 0;
    for (int i = 0; i < amounts.length; i++) {
      if (amounts[i] <= 0) continue;
      final double full = math.pi * 2 * amounts[i] / total;
      final double length = math.max(full - gap, 0.001);
      final double visible = math.min(length, math.max(sweepLimit - drawn, 0));
      if (visible > 0) {
        canvas.drawArc(
          rect,
          start + gap / 2,
          visible,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = thickness
            ..strokeCap = StrokeCap.butt
            ..color = colors[i % colors.length],
        );
      }
      drawn += full;
      start += full;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.progress != progress ||
      old.thickness != thickness ||
      old.trackColor != trackColor ||
      !_sameList(old.amounts, amounts) ||
      !_sameList(old.colors, colors);

  static bool _sameList<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
