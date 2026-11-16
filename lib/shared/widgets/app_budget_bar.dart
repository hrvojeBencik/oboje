import 'package:flutter/material.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/theme.dart';
import '../../core/util/money.dart';
import '../../features/lists/domain/budget/list_budget.dart';
import 'app_amount_text.dart';

/// Money against a budget (BudgetBar README): an 8px `surface-alt` pill
/// track, [spent] as the solid `accent` fill and [planned] as a softer
/// fill behind it. Over budget (planned > [budget]) the fills and the
/// spent figure turn `negative` and a line states the overage in words.
///
/// The full variant shows "Spent so far" / "Budget" labels, the two
/// amounts (digits roll in `duration-slow`) and the remaining/over line.
/// The [compact] variant is the track with one "€X of €Y" caption, for
/// list cards. Fills grow from their previous width in `duration-slow`;
/// with Reduce Motion they jump. The whole bar is one semantics label.
class AppBudgetBar extends StatelessWidget {
  const AppBudgetBar({
    super.key,
    required this.budget,
    required this.planned,
    required this.spent,
    required this.currency,
    this.compact = false,
  });

  /// Amounts in minor units of [currency].
  final int budget;
  final int planned;
  final int spent;
  final String currency;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final ListBudget b = ListBudget(
      budget: budget,
      planned: planned,
      spent: spent,
    );
    String money(int v) => formatMoney(v, currency: currency);
    final String status = b.isOver
        ? l10n.budgetOverBy(money(b.overBy))
        : l10n.budgetRemaining(money(b.remaining));
    final Color fill = b.isOver ? c.negative : c.accent;
    final Color statusColor = b.isOver ? c.negative : c.textMuted;

    final Widget track = _Track(
      spent: b.spentFraction,
      planned: b.plannedFraction,
      fill: fill,
    );

    return Semantics(
      container: true,
      label: l10n.budgetSemantics(
        money(b.budget),
        money(b.spent),
        money(b.planned),
        status,
      ),
      excludeSemantics: true,
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                track,
                const SizedBox(height: AppSpacing.space1),
                AppTabularText(
                  l10n.budgetOf(money(b.spent), money(b.budget)),
                  style: context.textStyles.caption.copyWith(
                    color: b.isOver ? c.negative : c.textMuted,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.budgetSpentSoFar,
                      style: context.textStyles.caption,
                    ),
                    Text(l10n.budget, style: context.textStyles.caption),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    AppAmountText(
                      money(b.spent),
                      style: context.textStyles.title.copyWith(
                        color: b.isOver ? c.negative : c.text,
                      ),
                    ),
                    AppTabularText(
                      money(b.budget),
                      style: context.textStyles.heading.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space2),
                track,
                const SizedBox(height: AppSpacing.space2),
                Text(
                  status,
                  key: const Key('appBudgetStatus'),
                  style: context.textStyles.caption.copyWith(
                    color: statusColor,
                  ),
                ),
              ],
            ),
    );
  }
}

/// The pill track: a soft [planned] fill behind a solid [spent] fill,
/// both fractions of the full width (0..1).
class _Track extends StatelessWidget {
  const _Track({
    required this.spent,
    required this.planned,
    required this.fill,
  });

  final double spent;
  final double planned;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final Duration duration = context.motion(AppMotion.durationSlow);
    Widget bar(Key key, double value, Color color) =>
        TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value),
          duration: duration,
          curve: AppMotion.easeStandard,
          builder: (BuildContext context, double v, _) => FractionallySizedBox(
            key: key,
            alignment: Alignment.centerLeft,
            widthFactor: v,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(AppRadius.radiusPill),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      child: SizedBox(
        width: double.infinity,
        height: AppSpacing.space2,
        child: ColoredBox(
          color: context.colors.surfaceAlt,
          child: Stack(
            fit: StackFit.expand,
            children: [
              bar(
                const Key('appBudgetPlannedFill'),
                planned,
                fill.withValues(alpha: 0.28),
              ),
              bar(const Key('appBudgetSpentFill'), spent, fill),
            ],
          ),
        ),
      ),
    );
  }
}
