import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/spending_overview.dart';
import '../bloc/add_transaction_prefill.dart';
import '../bloc/spending_overview_cubit.dart';
import '../bloc/spending_overview_state.dart';
import 'add_transaction_sheet.dart';
import 'category_monogram.dart';
import 'spending_donut.dart';
import 'spending_format.dart';
import 'transaction_row.dart';

/// "By category": the donut, then the categories ranked by amount, each
/// with its share and a thin bar. Tapping a category opens that month's
/// expenses in it under the row; tapping an expense edits it.
class SpendingCategorySection extends StatelessWidget {
  const SpendingCategorySection({
    super.key,
    required this.state,
    required this.currency,
  });

  final SpendingOverviewLoaded state;
  final String currency;

  static const String noCategoryKey = '';

  String _name(AppLocalizations l10n, CategorySpend spend) =>
      state.categoriesById[spend.categoryId]?.name ??
      l10n.overviewUncategorized;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final List<CategorySpend> spends = state.overview.categories;
    final List<Color> colors = [
      for (int i = 0; i < spends.length; i++) spendingRankColor(c, i),
    ];
    final String summary = [
      for (final CategorySpend s in spends)
        l10n.overviewCategorySemantics(_name(l10n, s), s.sharePercent),
    ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.overviewByCategory),
        const SizedBox(height: AppSpacing.space2),
        Center(
          child: SpendingDonut(
            amounts: [for (final CategorySpend s in spends) s.amount],
            colors: colors,
            trackColor: c.surfaceAlt,
            semanticsLabel: l10n.overviewChartSemantics(summary),
            animationKey: state.month,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < spends.length; i++)
                _CategoryRow(
                  spend: spends[i],
                  name: _name(l10n, spends[i]),
                  color: colors[i],
                  currency: currency,
                  share: spends[i].amount / spends.first.amount,
                  selected:
                      state.selectedCategoryId ==
                      (spends[i].categoryId ?? noCategoryKey),
                  showDivider: i < spends.length - 1,
                  state: state,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.spend,
    required this.name,
    required this.color,
    required this.currency,
    required this.share,
    required this.selected,
    required this.showDivider,
    required this.state,
  });

  final CategorySpend spend;
  final String name;
  final Color color;
  final String currency;

  /// This category's amount relative to the largest, for the bar length.
  final double share;
  final bool selected;
  final bool showDivider;
  final SpendingOverviewLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String key =
        spend.categoryId ?? SpendingCategorySection.noCategoryKey;
    return Column(
      children: [
        Semantics(
          button: true,
          expanded: selected,
          child: AppPressable(
            onTap: () {
              AppHaptics.tap();
              context.read<SpendingOverviewCubit>().toggleCategory(key);
            },
            pressedScale: 0.98,
            builder: (BuildContext context, AppPressState _) => Padding(
              key: Key('spendingCategory:$key'),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CategoryMonogram(
                        name: name,
                        size: 32,
                        background: color.withValues(alpha: 0.18),
                        foreground: color,
                      ),
                      const SizedBox(width: AppSpacing.space3),
                      Expanded(
                        child: Text(
                          name,
                          style: context.textStyles.bodyLg,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space2),
                      AppTabularText(
                        formatMoney(spend.amount, currency: currency),
                        style: context.textStyles.bodyLg.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Row(
                    children: [
                      // Lines the bar up with the name, past the monogram.
                      const SizedBox(width: 32 + AppSpacing.space3),
                      Expanded(
                        child: _ThinBar(
                          fraction: share,
                          color: color,
                          track: color.withValues(alpha: 0.14),
                          animationKey: state.month,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space3),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${spend.sharePercent}%',
                          textAlign: TextAlign.end,
                          style: context.textStyles.caption.copyWith(
                            color: color,
                            fontWeight: FontWeight.w700,
                          ),
                          semanticsLabel: l10n.overviewCategorySemantics(
                            name,
                            spend.sharePercent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: context.motion(AppMotion.durationBase),
          curve: AppMotion.easeStandard,
          alignment: Alignment.topCenter,
          child: selected
              ? _Expenses(spend: spend, state: state, currency: currency)
              : const SizedBox(width: double.infinity),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            indent: AppSpacing.space4,
            endIndent: AppSpacing.space4,
            color: c.line,
          ),
      ],
    );
  }
}

class _Expenses extends StatelessWidget {
  const _Expenses({
    required this.spend,
    required this.state,
    required this.currency,
  });

  final CategorySpend spend;
  final SpendingOverviewLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final Category? category = state.categoriesById[spend.categoryId];
    final int count = spend.transactions.length;
    return Container(
      key: Key('spendingExpenses:${spend.categoryId ?? ''}'),
      color: context.colors.surfaceAlt.withValues(alpha: 0.5),
      child: Column(
        children: [
          for (int i = 0; i < count; i++)
            TransactionRow(
              transaction: spend.transactions[i],
              category: category,
              fund: null,
              currency: currency,
              myName: state.myName,
              partnerName: state.partnerName,
              showDivider: i < count - 1,
              onTap: () => _edit(context, spend.transactions[i]),
            ),
        ],
      ),
    );
  }

  void _edit(BuildContext context, Transaction t) {
    showAddTransactionSheet(
      context,
      prefill: AddTransactionPrefill.existing(t),
    );
  }
}

/// A 6px bar: [fraction] of the track filled, growing in once.
class _ThinBar extends StatelessWidget {
  const _ThinBar({
    required this.fraction,
    required this.color,
    required this.track,
    required this.animationKey,
  });

  final double fraction;
  final Color color;
  final Color track;
  final Object animationKey;

  @override
  Widget build(BuildContext context) {
    final Duration duration = context.motion(AppMotion.durationSlow);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      child: SizedBox(
        height: 6,
        child: ColoredBox(
          color: track,
          child: TweenAnimationBuilder<double>(
            key: ValueKey<Object>(animationKey),
            tween: Tween<double>(
              begin: duration == Duration.zero ? fraction : 0,
              end: fraction,
            ),
            duration: duration,
            curve: AppMotion.easeStandard,
            builder: (BuildContext context, double value, Widget? _) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: value.clamp(0.0, 1.0),
                heightFactor: 1,
                child: ColoredBox(color: color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
