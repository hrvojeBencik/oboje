import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// The two-interlaced-arcs mark shown on [WelcomeScreen], matching the SVG
/// in `Welcome.dc.html` (48px, accent stroke, round caps).
class TwogetherLogoMark extends StatelessWidget {
  const TwogetherLogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSpacing.space12,
      height: AppSpacing.space12,
      child: CustomPaint(painter: _LogoPainter(context.colors.accent)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    final double r = size.width * 10 / 48;
    canvas
      ..drawArc(
        Rect.fromCircle(center: Offset(r + 4, size.height - r - 4), radius: r),
        0.79,
        4.71,
        false,
        paint,
      )
      ..drawArc(
        Rect.fromCircle(center: Offset(size.width - r - 4, r + 4), radius: r),
        3.93,
        4.71,
        false,
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
