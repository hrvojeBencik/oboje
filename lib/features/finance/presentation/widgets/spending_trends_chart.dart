import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../domain/spending_trends.dart';

/// Custom-painted bar chart of monthly spending over 6 or 12 months.
///
/// Bars grow in with a short animation (`durationSlow`, `easeStandard`),
/// empty months show a stub bar, the focused month is highlighted in full
/// accent, and a dashed line marks the average across the range. Tapping any
/// bar selects that month via [onMonthTap].
class SpendingTrendsChart extends StatelessWidget {
  const SpendingTrendsChart({
    super.key,
    required this.trends,
    required this.currency,
    required this.onMonthTap,
    this.height = 140,
  });

  final SpendingTrends trends;
  final String currency;
  final ValueChanged<DateTime> onMonthTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final Duration duration = context.motion(AppMotion.durationSlow);
    final Object animKey = Object.hash(
      trends.rangeMonths,
      trends.selectedCategoryId,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  key: ValueKey<Object>(animKey),
                  tween: Tween<double>(
                    begin: duration == Duration.zero ? 1 : 0,
                    end: 1,
                  ),
                  duration: duration,
                  curve: AppMotion.easeStandard,
                  builder: (BuildContext context, double progress, _) =>
                      _TrendsCanvas(trends: trends, progress: progress),
                ),
              ),
              Positioned.fill(
                child: _TrendsTapTargets(
                  trends: trends,
                  currency: currency,
                  onMonthTap: onMonthTap,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.space1),
        _TrendsMonthLabels(trends: trends),
      ],
    );
  }
}

class _TrendsCanvas extends StatelessWidget {
  const _TrendsCanvas({required this.trends, required this.progress});

  final SpendingTrends trends;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return CustomPaint(
      painter: TrendsBarPainter(
        months: trends.months,
        focusMonth: trends.focusMonth,
        currentMonth: trends.currentMonth,
        average: trends.average,
        barColor: c.accent.withValues(alpha: 0.36),
        highlightColor: c.accent,
        stubColor: c.line,
        baselineColor: c.line,
        averageLineColor: c.textMuted.withValues(alpha: 0.65),
        progress: progress,
      ),
    );
  }
}

class _TrendsTapTargets extends StatelessWidget {
  const _TrendsTapTargets({
    required this.trends,
    required this.currency,
    required this.onMonthTap,
  });

  final SpendingTrends trends;
  final String currency;
  final ValueChanged<DateTime> onMonthTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MonthlySpend entry in trends.months)
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.trendsBarSemantics(
                DateFormat.yMMMM(locale).format(entry.month),
                formatMoney(entry.total, currency: currency),
              ),
              child: GestureDetector(
                key: Key(
                  'trendsBar_${entry.month.year}-'
                  '${entry.month.month.toString().padLeft(2, '0')}',
                ),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  AppHaptics.selection();
                  onMonthTap(entry.month);
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _TrendsMonthLabels extends StatelessWidget {
  const _TrendsMonthLabels({required this.trends});

  final SpendingTrends trends;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toString();
    final DateFormat fmt = trends.rangeMonths > 6
        ? DateFormat('MMMMM', locale)
        : DateFormat.MMM(locale);
    final AppColorTokens c = context.colors;

    return Row(
      children: [
        for (final MonthlySpend entry in trends.months)
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                fmt.format(entry.month),
                maxLines: 1,
                style: context.textStyles.caption.copyWith(
                  color: entry.month == trends.focusMonth
                      ? c.accentText
                      : c.textMuted,
                  fontWeight: entry.month == trends.focusMonth
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

@visibleForTesting
class TrendsBarPainter extends CustomPainter {
  TrendsBarPainter({
    required this.months,
    required this.focusMonth,
    required this.currentMonth,
    required this.average,
    required this.barColor,
    required this.highlightColor,
    required this.stubColor,
    required this.baselineColor,
    required this.averageLineColor,
    required this.progress,
  });

  final List<MonthlySpend> months;
  final DateTime focusMonth;
  final DateTime currentMonth;
  final int average;
  final Color barColor;
  final Color highlightColor;
  final Color stubColor;
  final Color baselineColor;
  final Color averageLineColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (months.isEmpty) return;
    const double topPad = 8;
    const double dotArea = 8;
    final double chartBottom = size.height - dotArea;
    final double usableHeight = chartBottom - topPad;
    // Too short to draw bars (tiny layout, huge text scale): nothing to show.
    if (usableHeight <= 0) return;
    final double slot = size.width / months.length;
    final double barWidth = (slot * 0.56).clamp(6.0, 26.0);
    final int peak = months.fold<int>(
      average,
      (int m, MonthlySpend s) => s.total > m ? s.total : m,
    );

    canvas.drawLine(
      Offset(0, chartBottom),
      Offset(size.width, chartBottom),
      Paint()
        ..color = baselineColor
        ..strokeWidth = 1,
    );

    for (int i = 0; i < months.length; i++) {
      final MonthlySpend item = months[i];
      final double cx = slot * i + slot / 2;
      final bool isFocus = item.month == focusMonth;
      final bool isCurrent = item.month == currentMonth;
      if (item.total > 0 && peak > 0) {
        final double h = (usableHeight * item.total / peak * progress).clamp(
          math.min(3.0, usableHeight),
          usableHeight,
        );
        final RRect bar = RRect.fromRectAndCorners(
          Rect.fromLTWH(cx - barWidth / 2, chartBottom - h, barWidth, h),
          topLeft: const Radius.circular(AppRadius.radiusSm),
          topRight: const Radius.circular(AppRadius.radiusSm),
        );
        canvas.drawRRect(
          bar,
          Paint()..color = isFocus ? highlightColor : barColor,
        );
      } else {
        const double stubHeight = 3;
        final RRect stub = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            cx - barWidth / 2,
            chartBottom - stubHeight,
            barWidth,
            stubHeight,
          ),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        );
        canvas.drawRRect(
          stub,
          Paint()
            ..color = isFocus
                ? highlightColor.withValues(alpha: 0.5)
                : stubColor,
        );
      }
      if (isCurrent) {
        canvas.drawCircle(
          Offset(cx, chartBottom + dotArea / 2 + 1),
          2,
          Paint()..color = highlightColor,
        );
      }
    }

    if (average > 0 && peak > 0) {
      final double y = chartBottom - usableHeight * average / peak;
      final Paint dashPaint = Paint()
        ..color = averageLineColor
        ..strokeWidth = 1.25;
      const double dash = 4;
      const double gap = 4;
      double x = 0;
      while (x < size.width) {
        final double endX = (x + dash).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(endX, y), dashPaint);
        x += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(TrendsBarPainter old) =>
      old.progress != progress ||
      old.average != average ||
      old.focusMonth != focusMonth ||
      old.currentMonth != currentMonth ||
      old.barColor != barColor ||
      old.highlightColor != highlightColor ||
      old.stubColor != stubColor ||
      old.baselineColor != baselineColor ||
      old.averageLineColor != averageLineColor ||
      old.months.length != months.length ||
      !_same(old.months, months);

  static bool _same(List<MonthlySpend> a, List<MonthlySpend> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
