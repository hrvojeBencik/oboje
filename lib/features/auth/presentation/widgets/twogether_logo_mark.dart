import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// The Oboje mark shown on [WelcomeScreen]: two open arcs, the same
/// geometry as the app icon (`tool/brand/oboje_mark.py`), in the accent
/// colour.
///
/// In the icon's 1024 grid the arcs have radius 213 and stroke 100, with
/// centres ±(213.5, 85.5) from the middle; the left arc is open towards
/// the bottom right and the right arc towards the top left. Here the same
/// proportions are scaled so the whole mark fills [width].
class TwogetherLogoMark extends StatelessWidget {
  const TwogetherLogoMark({
    super.key,
    this.width = 64,
    this.color,
    this.semanticLabel,
  });

  /// Width of the mark; the height follows from its proportions.
  final double width;

  /// Stroke colour; defaults to the theme accent.
  final Color? color;

  /// Read out by screen readers; the mark is decorative when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final Widget mark = SizedBox(
      width: width,
      height: width * _LogoPainter.extentY / _LogoPainter.extentX,
      child: CustomPaint(painter: _LogoPainter(color ?? context.colors.accent)),
    );
    final String? label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: mark);
    return Semantics(label: label, image: true, child: mark);
  }
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.color);

  final Color color;

  static const double _radius = 213;
  static const double _stroke = 100;
  static const double _dx = 213.5;
  static const double _dy = 85.5;

  /// Full width and height of the mark in icon-grid units, strokes included.
  static const double extentX = 2 * (_dx + _radius + _stroke / 2);
  static const double extentY = 2 * (_dy + _radius + _stroke / 2);

  @override
  void paint(Canvas canvas, Size size) {
    final double u = size.width / extentX;
    final Offset c = size.center(Offset.zero);
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke * u
      ..strokeCap = StrokeCap.round;
    const double sweep = 3 * math.pi / 2;
    canvas
      ..drawArc(
        Rect.fromCircle(
          center: c + Offset(-_dx * u, -_dy * u),
          radius: _radius * u,
        ),
        math.pi / 2,
        sweep,
        false,
        paint,
      )
      ..drawArc(
        Rect.fromCircle(
          center: c + Offset(_dx * u, _dy * u),
          radius: _radius * u,
        ),
        -math.pi / 2,
        sweep,
        false,
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
