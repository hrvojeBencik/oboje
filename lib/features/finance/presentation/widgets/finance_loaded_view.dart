import '../../../../core/session/currency_scope.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_segmented_control.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'category_budgets_card.dart';
import 'finance_funds_view.dart';
import 'finance_header.dart';
import 'finance_transactions_view.dart';
import 'monthly_budget_card.dart';
import 'recurring_entry_card.dart';

/// The populated screen, as slivers: [FinanceHeader], the recurring entry
/// ([RecurringEntryCard]), the Transactions/Funds
/// segmented control, then whichever segment's view.
class FinanceLoadedView extends StatelessWidget {
  const FinanceLoadedView({super.key, required this.state});

  final FinanceLoaded state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FinanceCubit cubit = context.read<FinanceCubit>();
    final String currency = context.partnershipCurrency;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinanceHeader(state: state, currency: currency),
              const SizedBox(height: AppSpacing.space4),
              const MonthlyBudgetCard(),
              const CategoryBudgetsCard(),
              const SizedBox(height: AppSpacing.space3),
              const RecurringEntryCard(),
              const SizedBox(height: AppSpacing.space4),
              AppSegmentedControl(
                segments: [l10n.segmentTransactions, l10n.segmentFunds],
                selectedIndex: state.segment.index,
                onChanged: (int i) =>
                    cubit.setSegment(FinanceSegment.values[i]),
              ),
              const SizedBox(height: AppSpacing.space4),
            ],
          ),
        ),
        if (state.segment == FinanceSegment.transactions)
          FinanceTransactionsView(state: state, currency: currency)
        else
          FinanceFundsView(state: state, currency: currency),
      ],
    );
  }
}
