import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// The text of `AppCheckRow` (CheckRow README): `body-lg`, fading to
/// `text-muted` in `duration-base` when [checked], with a 1.5px strike
/// that draws from left to right across every line in the same time.
/// With Reduce Motion the strike and colour change at once.
class AppCheckRowText extends StatelessWidget {
  const AppCheckRowText({super.key, required this.text, required this.checked});

  final String text;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final Duration duration = context.motion(AppMotion.durationBase);
    final TextStyle style = context.textStyles.bodyLg.copyWith(
      color: checked ? c.textMuted : c.text,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: checked ? 1 : 0),
      duration: duration,
      curve: AppMotion.easeStandard,
      builder: (BuildContext context, double progress, Widget? child) {
        return CustomPaint(
          key: const Key('appCheckRowStrike'),
          foregroundPainter: AppStrikePainter(
            text: text,
            style: style,
            textScaler: MediaQuery.textScalerOf(context),
            textDirection: Directionality.of(context),
            progress: progress,
            color: c.textMuted,
          ),
          child: child,
        );
      },
      child: AnimatedDefaultTextStyle(
        duration: duration,
        style: style,
        child: Text(text),
      ),
    );
  }
}

/// Paints the check-off strike over [text] laid out with [style]: one
/// line per text line, drawn left to right as [progress] goes 0 → 1.
class AppStrikePainter extends CustomPainter {
  AppStrikePainter({
    required this.text,
    required this.style,
    required this.textScaler,
    required this.textDirection,
    required this.progress,
    required this.color,
  });

  final String text;
  final TextStyle style;
  final TextScaler textScaler;
  final TextDirection textDirection;
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout(maxWidth: size.width);
    final List<LineMetrics> lines = painter.computeLineMetrics();
    painter.dispose();
    final double total = lines.fold(
      0,
      (double s, LineMetrics l) => s + l.width,
    );
    double remaining = total * progress;
    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    for (final LineMetrics line in lines) {
      if (remaining <= 0) break;
      final double w = remaining < line.width ? remaining : line.width;
      final double y = line.baseline - line.ascent * 0.32;
      canvas.drawLine(Offset(line.left, y), Offset(line.left + w, y), paint);
      remaining -= line.width;
    }
  }

  @override
  bool shouldRepaint(AppStrikePainter old) =>
      old.progress != progress ||
      old.text != text ||
      old.color != color ||
      old.style != style;
}
