import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../domain/spending_overview.dart';
import 'spending_format.dart';

/// The month's total spent, large with rolling tabular digits, and the
/// comparison chip with the previous month. The chip is the only place
/// semantic colour appears: spending less is `positive`, more is
/// `negative`, "first month" and "same" stay neutral.
class SpendingTotalBlock extends StatelessWidget {
  const SpendingTotalBlock({
    super.key,
    required this.total,
    required this.comparison,
    required this.month,
    required this.currency,
  });

  final int total;
  final SpendComparison comparison;
  final DateTime month;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.overviewTotalCaption,
          style: context.textStyles.overline,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.space2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: AppAmountText(formatMoney(total, currency: currency)),
        ),
        const SizedBox(height: AppSpacing.space3),
        _ComparisonChip(
          comparison: comparison,
          previousMonth: DateTime(month.year, month.month - 1),
          currency: currency,
        ),
      ],
    );
  }
}

class _ComparisonChip extends StatelessWidget {
  const _ComparisonChip({
    required this.comparison,
    required this.previousMonth,
    required this.currency,
  });

  final SpendComparison comparison;
  final DateTime previousMonth;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String previous = spendingMonthInSentence(context, previousMonth);
    final (String text, Color bg, Color fg) = switch (comparison) {
      FirstMonth() => (l10n.overviewFirstMonth, c.surfaceAlt, c.textMuted),
      SpendSame() => (l10n.overviewSame(previous), c.surfaceAlt, c.textMuted),
      SpendLess(:final int difference) => (
        l10n.overviewLess(
          formatMoney(difference, currency: currency),
          previous,
        ),
        c.positiveSoft,
        c.positive,
      ),
      SpendMore(:final int difference) => (
        l10n.overviewMore(
          formatMoney(difference, currency: currency),
          previous,
        ),
        c.negativeSoft,
        c.negative,
      ),
    };
    return DecoratedBox(
      key: const Key('spendingComparisonChip'),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space1 + 2,
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: context.textStyles.label.copyWith(color: fg),
        ),
      ),
    );
  }
}
