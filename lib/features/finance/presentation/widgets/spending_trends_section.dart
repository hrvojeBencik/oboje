import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../../domain/spending_trends.dart';
import '../bloc/spending_overview_cubit.dart';
import '../bloc/spending_trends_cubit.dart';
import 'spending_trends_chart.dart';

/// "Trends" section on `SpendingOverviewScreen`: 6/12-month toggle, top-5
/// category chips, custom-painted bar chart with dashed average line, and
/// difference-to-average caption. Tapping a bar moves the overview to that
/// month.
class SpendingTrendsSection extends StatelessWidget {
  const SpendingTrendsSection({super.key, required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<SpendingTrendsCubit, SpendingTrendsState>(
      builder: (BuildContext context, SpendingTrendsState state) {
        if (state is! SpendingTrendsLoaded) return const SizedBox.shrink();
        return Column(
          key: const Key('spendingTrendsSection'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(title: l10n.trendsTitle),
            const SizedBox(height: AppSpacing.space2),
            _TrendsCard(trends: state.trends, currency: currency),
          ],
        );
      },
    );
  }
}

class _TrendsCard extends StatelessWidget {
  const _TrendsCard({required this.trends, required this.currency});

  final SpendingTrends trends;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SpendingTrendsCubit trendsCubit = context.read<SpendingTrendsCubit>();
    final SpendingOverviewCubit overviewCubit = context
        .read<SpendingOverviewCubit>();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.space3,
        children: [
          AppSegmentedControl(
            key: const Key('trendsRangeToggle'),
            segments: [l10n.trendsRange6, l10n.trendsRange12],
            selectedIndex: trends.rangeMonths == 6 ? 0 : 1,
            onChanged: (int i) => trendsCubit.setRange(i == 0 ? 6 : 12),
          ),
          if (trends.topCategories.isNotEmpty)
            _TrendsCategoryChips(
              trends: trends,
              onSelect: trendsCubit.selectCategory,
            ),
          SpendingTrendsChart(
            trends: trends,
            currency: currency,
            onMonthTap: (DateTime month) {
              trendsCubit.trackMonthTapped();
              overviewCubit.goToMonth(month);
            },
          ),
          _TrendsCaption(trends: trends, currency: currency),
        ],
      ),
    );
  }
}

class _TrendsCategoryChips extends StatelessWidget {
  const _TrendsCategoryChips({required this.trends, required this.onSelect});

  final SpendingTrends trends;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: AppSpacing.space2,
        children: [
          AppChip(
            key: const Key('trendsChip_all'),
            label: l10n.trendsAllCategories,
            selected: trends.selectedCategoryId == null,
            onTap: () => onSelect(null),
          ),
          for (final TrendsCategoryOption option in trends.topCategories)
            AppChip(
              key: Key('trendsChip_${option.id}'),
              label: option.name,
              selected: trends.selectedCategoryId == option.id,
              onTap: () => onSelect(option.id),
            ),
        ],
      ),
    );
  }
}

class _TrendsCaption extends StatelessWidget {
  const _TrendsCaption({required this.trends, required this.currency});

  final SpendingTrends trends;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String diff = formatMoney(
      trends.differenceFromAverage,
      currency: currency,
    );
    final (String text, Color color) = switch (trends.comparisonKind) {
      TrendsComparisonKind.empty => (
        l10n.trendsEmptyCaption(trends.rangeMonths),
        c.textMuted,
      ),
      TrendsComparisonKind.tooNew => (l10n.trendsTooNewCaption, c.textMuted),
      TrendsComparisonKind.more => (
        l10n.trendsMoreThanAverage(diff, trends.averageMonths),
        c.negative,
      ),
      TrendsComparisonKind.less => (
        l10n.trendsLessThanAverage(diff, trends.averageMonths),
        c.positive,
      ),
      TrendsComparisonKind.same => (
        l10n.trendsSameAsAverage(trends.averageMonths),
        c.textMuted,
      ),
    };

    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            key: const Key('trendsCaption'),
            style: context.textStyles.caption.copyWith(color: color),
          ),
        ),
        if (trends.average > 0 &&
            trends.comparisonKind != TrendsComparisonKind.tooNew) ...[
          const SizedBox(width: AppSpacing.space2),
          Text(
            l10n.trendsAverageLabel(
              formatMoney(trends.average, currency: currency),
            ),
            key: const Key('trendsAverageLabel'),
            // Matches the dashed average line, so it reads as its legend.
            style: context.textStyles.caption.copyWith(
              color: AppChartPalette.forRank(c, 2),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
