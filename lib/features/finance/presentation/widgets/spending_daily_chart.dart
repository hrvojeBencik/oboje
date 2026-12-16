import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// A small bar chart of spending per day of the month, drawn with a
/// [CustomPainter]. Bars are the accent, the month's biggest day stands out
/// in the amber chart hue, and [todayIndex] (0-based) marks today with the
/// full accent and a dot under the bar; pass `null` for a past month. Bars grow from the
/// baseline (`duration-slow`, `ease-standard`), re-growing when
/// [animationKey] changes; with Reduce Motion they are drawn in full.
class SpendingDailyChart extends StatelessWidget {
  const SpendingDailyChart({
    super.key,
    required this.byDay,
    required this.todayIndex,
    required this.semanticsLabel,
    required this.animationKey,
    this.height = 96,
  });

  final List<int> byDay;
  final int? todayIndex;
  final String semanticsLabel;
  final Object animationKey;
  final double height;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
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
            size: Size(double.infinity, height),
            painter: _DailyPainter(
              byDay: byDay,
              todayIndex: todayIndex,
              barColor: c.accent.withValues(alpha: 0.62),
              todayColor: c.accent,
              peakColor: AppChartPalette.forRank(c, 2),
              baselineColor: c.line,
              progress: progress,
            ),
          );
        },
      ),
    );
  }
}

class _DailyPainter extends CustomPainter {
  _DailyPainter({
    required this.byDay,
    required this.todayIndex,
    required this.barColor,
    required this.todayColor,
    required this.peakColor,
    required this.baselineColor,
    required this.progress,
  });

  final List<int> byDay;
  final int? todayIndex;
  final Color barColor;
  final Color todayColor;
  final Color peakColor;
  final Color baselineColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (byDay.isEmpty) return;
    const double dotArea = 8;
    final double chartHeight = size.height - dotArea;
    final double slot = size.width / byDay.length;
    final double barWidth = (slot * 0.62).clamp(2.0, 12.0);
    final int peak = byDay.fold<int>(0, (int m, int v) => v > m ? v : m);
    final int peakIndex = byDay.indexOf(peak);

    canvas.drawLine(
      Offset(0, chartHeight),
      Offset(size.width, chartHeight),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    for (int i = 0; i < byDay.length; i++) {
      final double cx = slot * i + slot / 2;
      final bool isToday = i == todayIndex;
      if (byDay[i] > 0 && peak > 0) {
        final double h = (chartHeight - 2) * byDay[i] / peak * progress;
        final RRect bar = RRect.fromRectAndCorners(
          Rect.fromLTWH(cx - barWidth / 2, chartHeight - h, barWidth, h),
          topLeft: Radius.circular(barWidth / 2),
          topRight: Radius.circular(barWidth / 2),
        );
        final Color color = isToday
            ? todayColor
            : i == peakIndex
            ? peakColor
            : barColor;
        canvas.drawRRect(bar, Paint()..color = color);
      }
      if (isToday) {
        canvas.drawCircle(
          Offset(cx, chartHeight + dotArea / 2 + 1),
          2,
          Paint()..color = todayColor,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DailyPainter old) =>
      old.progress != progress ||
      old.todayIndex != todayIndex ||
      old.barColor != barColor ||
      old.todayColor != todayColor ||
      old.peakColor != peakColor ||
      old.baselineColor != baselineColor ||
      old.byDay.length != byDay.length ||
      !_same(old.byDay, byDay);

  static bool _same(List<int> a, List<int> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
