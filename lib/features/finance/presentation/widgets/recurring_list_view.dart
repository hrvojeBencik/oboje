import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/recurring_overview.dart';
import '../bloc/recurring_cubit.dart';
import '../bloc/recurring_state.dart';
import 'recurring_form_sheet.dart';
import 'recurring_rule_row.dart';
import 'recurring_summary_card.dart';

/// The populated `RecurringScreen` body: the monthly summary, then one
/// card per group (Subscriptions, Bills, Income and savings) with its
/// monthly subtotal, rules soonest first and paused ones last. Each part
/// rises in on first show; a rule moving between groups (marked as a
/// subscription, paused) resizes its card smoothly. The empty state
/// shows when there are no rules yet.
class RecurringListView extends StatelessWidget {
  const RecurringListView({super.key, required this.state});

  final RecurringLoaded state;

  void _edit(BuildContext context, [RecurringRule? rule]) =>
      showRecurringFormSheet(
        context,
        categories: state.categories,
        funds: state.funds,
        partnerName: state.partnerName,
        rule: rule,
      );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.rules.isEmpty) {
      return AppEmptyState(
        title: l10n.emptyRecurringTitle,
        body: l10n.emptyRecurringBody,
        actionLabel: l10n.newRecurring,
        actionVariant: AppButtonVariant.finance,
        onAction: () => _edit(context),
      );
    }

    final String currency = context.partnershipCurrency;
    final RecurringOverview overview = buildRecurringOverview(state.rules);
    final DateTime now = getIt<Clock>().now();

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.space6),
      children: [
        AppEntrance(
          child: RecurringSummaryCard(overview: overview, currency: currency),
        ),
        for (final (int i, RecurringSection section)
            in overview.sections.indexed)
          AppEntrance(
            key: ValueKey<RecurringGroup>(section.group),
            index: i + 1,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space6),
              child: _Section(
                first: i == 0,
                section: section,
                currency: currency,
                now: now,
                categoriesById: {
                  for (final Category c in state.categories) c.id: c,
                },
                fundsById: {for (final Fund f in state.funds) f.id: f},
                onEdit: (RecurringRule rule) => _edit(context, rule),
              ),
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.first,
    required this.section,
    required this.currency,
    required this.now,
    required this.categoriesById,
    required this.fundsById,
    required this.onEdit,
  });

  /// The topmost card, whose first row teaches the swipe once.
  final bool first;
  final RecurringSection section;
  final String currency;
  final DateTime now;
  final Map<String, Category> categoriesById;
  final Map<String, Fund> fundsById;
  final ValueChanged<RecurringRule> onEdit;

  String _title(AppLocalizations l10n) => switch (section.group) {
    RecurringGroup.subscriptions => l10n.recurringSectionSubscriptions,
    RecurringGroup.bills => l10n.recurringSectionBills,
    RecurringGroup.incomeAndSavings => l10n.recurringSectionIncome,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final RecurringCubit cubit = context.read<RecurringCubit>();
    final List<RecurringRule> rules = section.rules;
    final int count = rules.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: AppSectionHeader(title: _title(l10n))),
            if (section.monthlyTotal case final int total)
              AnimatedSwitcher(
                duration: AppMotion.durationFast,
                child: Text(
                  l10n.recurringPerMonth(
                    formatMoney(total, currency: currency),
                  ),
                  key: ValueKey<int>(total),
                  style: context.textStyles.caption,
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.space2),
        AnimatedSize(
          duration: AppMotion.resolve(context, AppMotion.durationBase),
          curve: AppMotion.easeStandard,
          alignment: Alignment.topCenter,
          child: AppCard(
            child: Column(
              children: [
                for (int i = 0; i < count; i++)
                  AppSwipeToDelete(
                    key: ValueKey(rules[i].id),
                    borderRadius: AppSwipeToDelete.radiusFor(
                      i,
                      count,
                      AppRadius.radiusMd,
                    ),
                    peekKey: first && i == 0 ? 'swipe:recurring' : null,
                    onDismissed: () => cubit.deleteRule(rules[i].id),
                    child: RecurringRuleRow(
                      rule: rules[i],
                      category: categoriesById[rules[i].categoryId],
                      fund: fundsById[rules[i].fundId],
                      currency: currency,
                      now: now,
                      showDivider: i < count - 1,
                      onActiveChanged: (bool active) =>
                          cubit.setRuleActive(rules[i].id, active),
                      onTap: () => onEdit(rules[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
