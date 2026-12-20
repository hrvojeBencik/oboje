import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../finance/domain/entities/month_summary.dart';
import '../../../finance/domain/monthly_budget.dart';
import '../../../finance/presentation/bloc/monthly_budget_cubit.dart';
import '../../../finance/presentation/bloc/monthly_budget_state.dart';

/// [HomeSpendHero] with the couple's monthly limit: watches it through its
/// own [MonthlyBudgetCubit] (refreshing on app resume, so the 1st of a new
/// month rolls over) and shows the progress against it only while a limit
/// is set.
class HomeSpendHeroSection extends StatefulWidget {
  const HomeSpendHeroSection({
    super.key,
    required this.summary,
    required this.currency,
    this.onTap,
  });

  final MonthSummary summary;
  final String currency;
  final VoidCallback? onTap;

  @override
  State<HomeSpendHeroSection> createState() => _HomeSpendHeroSectionState();
}

class _HomeSpendHeroSectionState extends State<HomeSpendHeroSection>
    with WidgetsBindingObserver {
  late final MonthlyBudgetCubit _budget;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _budget = getIt<MonthlyBudgetCubit>()..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _budget.refreshIfDateChanged();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_budget.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyBudgetCubit, MonthlyBudgetState>(
      bloc: _budget,
      builder: (BuildContext context, MonthlyBudgetState state) =>
          HomeSpendHero(
            summary: widget.summary,
            currency: widget.currency,
            onTap: widget.onTap,
            budget: switch (state) {
              MonthlyBudgetActive(:final MonthlyBudget budget) => budget,
              _ => null,
            },
          ),
    );
  }
}

/// The one hero on Home (screen 6): what the couple spent together (or the
/// user alone, while they have no partner) in [summary]'s month and how many expenses that was, on the `hero`
/// surface. The amount rolls from zero when the hero first shows. [onTap]
/// opens the Money tab (`HomeBody` supplies it). With a monthly [budget]
/// set, a bar and "€X left · of €Y" show how much of the limit is used.
class HomeSpendHero extends StatefulWidget {
  const HomeSpendHero({
    super.key,
    required this.summary,
    required this.currency,
    this.onTap,
    this.budget,
  });

  final MonthSummary summary;
  final String currency;
  final VoidCallback? onTap;

  /// The current month's limit and spending, or `null` when no limit is set.
  final MonthlyBudget? budget;

  @override
  State<HomeSpendHero> createState() => _HomeSpendHeroState();
}

class _HomeSpendHeroState extends State<HomeSpendHero> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final MonthSummary summary = widget.summary;
    final String locale = Localizations.localeOf(context).toString();
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.onHero.withValues(alpha: 0.74),
    );

    return AppPressable(
      key: const Key('homeSpendHero'),
      onTap: widget.onTap,
      builder: (BuildContext context, AppPressState state) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.space5),
        decoration: BoxDecoration(
          color: c.hero,
          borderRadius: BorderRadius.circular(AppRadius.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space2,
          children: [
            Text(
              context.isSolo
                  ? l10n.homeSpent(
                      DateFormat('LLLL', locale).format(summary.month),
                    )
                  : l10n.homeSpentTogether(
                      DateFormat('LLLL', locale).format(summary.month),
                    ),
              style: caption,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AppAmountText(
                formatMoney(
                  _shown ? summary.spend : 0,
                  currency: widget.currency,
                ),
                style: context.textStyles.amountXl.copyWith(color: c.onHero),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeExpenseCount(summary.expenseCount),
                    style: caption,
                  ),
                ),
                if (widget.onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: c.onHero.withValues(alpha: 0.74),
                  ),
              ],
            ),
            if (widget.budget case final MonthlyBudget budget)
              _HeroBudget(
                budget: budget,
                currency: widget.currency,
                shown: _shown,
                caption: caption,
              ),
          ],
        ),
      ),
    );
  }
}

/// The monthly limit on the hero: a bar of the share used (white, `warning`
/// from 80%, `negative` past the limit), then "€X left" (or "€X over") and
/// "of €Y".
class _HeroBudget extends StatelessWidget {
  const _HeroBudget({
    required this.budget,
    required this.currency,
    required this.shown,
    required this.caption,
  });

  final MonthlyBudget budget;
  final String currency;
  final bool shown;
  final TextStyle caption;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    String money(int v) => formatMoney(v, currency: currency);
    // The hero is dark in both themes (cobalt or ink), so the tone colours
    // come from the dark set, which is tuned for dark grounds.
    final Color fill = switch (budget.tone) {
      MonthlyBudgetTone.normal => c.onHero,
      MonthlyBudgetTone.warning => AppColorTokens.dark.warning,
      MonthlyBudgetTone.over => AppColorTokens.dark.negative,
    };
    final String status = budget.isOver
        ? l10n.monthlyBudgetOver(money(budget.overBy))
        : l10n.monthlyBudgetLeft(money(budget.remaining));
    final String limit = l10n.monthlyBudgetOfLimit(money(budget.limit));
    final double target = shown ? budget.fraction : 0;

    return Semantics(
      key: const Key('homeSpendHeroBudget'),
      container: true,
      label: l10n.monthlyBudgetSemantics(
        money(budget.spent),
        money(budget.limit),
        status,
      ),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.space1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.space2,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radiusPill),
              child: SizedBox(
                height: 6,
                child: ColoredBox(
                  color: c.onHero.withValues(alpha: 0.2),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: target),
                    duration: context.motion(AppMotion.durationSlow),
                    curve: AppMotion.easeStandard,
                    builder: (BuildContext context, double v, Widget? _) =>
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FractionallySizedBox(
                            widthFactor: v.clamp(0.0, 1.0),
                            heightFactor: 1,
                            child: ColoredBox(color: fill),
                          ),
                        ),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.label.copyWith(color: c.onHero),
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                Text(limit, style: caption),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
