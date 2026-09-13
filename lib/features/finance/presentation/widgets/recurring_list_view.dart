import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/recurring_cubit.dart';
import '../bloc/recurring_state.dart';
import 'recurring_form_sheet.dart';
import 'recurring_rule_row.dart';

/// The populated `RecurringScreen` body: one card of swipe-to-delete
/// [RecurringRuleRow]s, or the empty state when there are no rules yet.
class RecurringListView extends StatelessWidget {
  const RecurringListView({super.key, required this.state});

  final RecurringLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (state.rules.isEmpty) {
      return AppEmptyState(
        icon: const Icon(Icons.repeat),
        title: l10n.emptyRecurringTitle,
        body: l10n.emptyRecurringBody,
        actionLabel: l10n.newRecurring,
        actionVariant: AppButtonVariant.finance,
        onAction: () => showRecurringFormSheet(
          context,
          categories: state.categories,
          funds: state.funds,
          partnerName: state.partnerName,
        ),
      );
    }

    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    final Map<String, Category> categoriesById = {
      for (final Category c in state.categories) c.id: c,
    };
    final Map<String, Fund> fundsById = {
      for (final Fund f in state.funds) f.id: f,
    };
    final RecurringCubit cubit = context.read<RecurringCubit>();
    final int count = state.rules.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSizes.s16),
      children: [
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < count; i++)
                Dismissible(
                  key: ValueKey(state.rules[i].id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => cubit.deleteRule(state.rules[i].id),
                  background: const _DeleteBackground(),
                  child: RecurringRuleRow(
                    rule: state.rules[i],
                    category: categoriesById[state.rules[i].categoryId],
                    fund: fundsById[state.rules[i].fundId],
                    currency: currency,
                    showDivider: i < count - 1,
                    onActiveChanged: (bool active) =>
                        cubit.setRuleActive(state.rules[i].id, active),
                    onTap: () => showRecurringFormSheet(
                      context,
                      categories: state.categories,
                      funds: state.funds,
                      partnerName: state.partnerName,
                      rule: state.rules[i],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSizes.s24),
      color: AppColors.dangerSoft,
      child: const Icon(Icons.delete_outline, color: AppColors.danger),
    );
  }
}
