import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/monthly_budget.dart';
import '../bloc/monthly_budget_cubit.dart';
import '../bloc/monthly_budget_state.dart';
import 'monthly_budget_sheet.dart';

/// "This month's budget" card near the top of the Money tab.
///
/// Watches the current calendar month's spending and the couple's optional
/// monthly limit via [MonthlyBudgetCubit], and refreshes on app resume so
/// month rollover on the 1st happens automatically.
class MonthlyBudgetCard extends StatefulWidget {
  const MonthlyBudgetCard({super.key});

  @override
  State<MonthlyBudgetCard> createState() => _MonthlyBudgetCardState();
}

class _MonthlyBudgetCardState extends State<MonthlyBudgetCard>
    with WidgetsBindingObserver {
  late final MonthlyBudgetCubit _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = getIt<MonthlyBudgetCubit>()..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _cubit.refreshIfDateChanged();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyBudgetCubit, MonthlyBudgetState>(
      bloc: _cubit,
      builder: (BuildContext context, MonthlyBudgetState state) {
        return MonthlyBudgetCardView(
          state: state,
          currency: context.partnershipCurrency,
          onTap: () {
            AppHaptics.tap();
            unawaited(showMonthlyBudgetSheet(context));
          },
        );
      },
    );
  }
}

/// Pure presentation of [MonthlyBudgetCard] for any [MonthlyBudgetState]:
/// collapses while loading, shows a calm prompt when empty, or renders the
/// spent/limit summary, animated progress bar, days left and daily hint.
class MonthlyBudgetCardView extends StatelessWidget {
  const MonthlyBudgetCardView({
    super.key,
    required this.state,
    required this.currency,
    required this.onTap,
  });

  final MonthlyBudgetState state;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.resolve(context, AppMotion.durationBase),
        child: switch (state) {
          MonthlyBudgetLoading() => const SizedBox(
            key: Key('monthlyBudgetLoading'),
            width: double.infinity,
          ),
          MonthlyBudgetEmpty() => _EmptyBudgetCard(onTap: onTap),
          MonthlyBudgetActive(:final budget) => _ActiveBudgetCard(
            budget: budget,
            currency: currency,
            onTap: onTap,
          ),
        },
      ),
    );
  }
}

class _EmptyBudgetCard extends StatelessWidget {
  const _EmptyBudgetCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;

    return AppCard(
      key: const Key('monthlyBudgetEmptyCard'),
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.space3),
      child: Row(
        spacing: AppSpacing.space3,
        children: [
          AppListTileIcon(
            icon: Icons.account_balance_wallet_outlined,
            background: c.accentSoft,
            foreground: c.accentText,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.monthlyBudgetTitle, style: context.textStyles.label),
                Text(
                  l10n.monthlyBudgetEmptyPrompt,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.caption,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: c.textMuted),
        ],
      ),
    );
  }
}

class _ActiveBudgetCard extends StatelessWidget {
  const _ActiveBudgetCard({
    required this.budget,
    required this.currency,
    required this.onTap,
  });

  final MonthlyBudget budget;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    String money(int v) => formatMoney(v, currency: currency);

    final Color barColor = switch (budget.tone) {
      MonthlyBudgetTone.normal => c.accent,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    final Color statusColor = switch (budget.tone) {
      MonthlyBudgetTone.normal => c.text,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    final Color spentColor = budget.isOver ? c.negative : c.text;

    final String status = budget.isOver
        ? l10n.monthlyBudgetOver(money(budget.overBy))
        : l10n.monthlyBudgetLeft(money(budget.remaining));
    final String spentFormatted = money(budget.spent);
    final String limitFormatted = money(budget.limit);
    final int? daily = budget.dailyAllowance;
    final String footer = <String>[
      l10n.monthlyBudgetDaysLeft(budget.daysLeft),
      if (daily != null && daily > 0) l10n.monthlyBudgetPerDay(money(daily)),
    ].join(' · ');

    return Semantics(
      container: true,
      button: true,
      label: l10n.monthlyBudgetSemantics(
        spentFormatted,
        limitFormatted,
        status,
      ),
      excludeSemantics: true,
      child: AppCard(
        key: const Key('monthlyBudgetActiveCard'),
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space2,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.monthlyBudgetTitle,
                  style: context.textStyles.caption,
                ),
                AppTabularText(
                  status,
                  key: const Key('monthlyBudgetStatus'),
                  style: context.textStyles.label.copyWith(color: statusColor),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                AppTabularText(
                  spentFormatted,
                  key: const Key('monthlyBudgetSpent'),
                  style: context.textStyles.title.copyWith(color: spentColor),
                ),
                const SizedBox(width: AppSpacing.space2),
                Flexible(
                  child: AppTabularText(
                    l10n.monthlyBudgetOfLimit(limitFormatted),
                    key: const Key('monthlyBudgetLimit'),
                    style: context.textStyles.caption,
                  ),
                ),
              ],
            ),
            AppProgressBar(
              key: const Key('monthlyBudgetBar'),
              value: budget.fraction,
              color: barColor,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: AppTabularText(
                    footer,
                    key: const Key('monthlyBudgetFooter'),
                    style: context.textStyles.caption,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: AppSizing.iconSmall,
                  color: c.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
