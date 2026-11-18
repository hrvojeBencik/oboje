import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/transaction_day_group.dart';
import '../bloc/add_transaction_prefill.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'add_transaction_sheet.dart';
import 'finance_filter_chips.dart';
import 'transaction_group.dart';
import '../../../../core/util/locale_case.dart';

/// The Transactions segment: filter chips + day groups, or
/// `EmptyFinance.dc.html`'s empty state when there is nothing to show
/// (which may be because filters exclude everything, not just an empty
/// month — the chips stay visible either way so filters can be cleared).
class FinanceTransactionsView extends StatelessWidget {
  const FinanceTransactionsView({
    super.key,
    required this.state,
    required this.currency,
  });

  final FinanceLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FinanceCubit cubit = context.read<FinanceCubit>();
    final Map<String, Category> categoriesById = {
      for (final Category c in state.categories) c.id: c,
    };
    final Map<String, Fund> fundsById = {
      for (final Fund f in state.funds) f.id: f,
    };

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinanceFilterChips(
                categories: state.categories,
                selectedCategoryId: state.categoryFilter,
                onSelect: cubit.setCategoryFilter,
              ),
              const SizedBox(height: AppSpacing.space4),
            ],
          ),
        ),
        if (state.groups.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: AppEmptyState(
              myInitial: _initial(state.myName),
              partnerInitial: _initial(state.partnerName),
              title: l10n.emptyFinanceTitle,
              body: l10n.emptyFinanceBody,
              actionLabel: l10n.emptyFinanceAction,
              actionVariant: AppButtonVariant.finance,
              onAction: () => showAddTransactionSheet(context),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(bottom: AppSpacing.space4),
            sliver: SliverList.separated(
              itemCount: state.groups.length,
              separatorBuilder: (BuildContext _, int _) =>
                  const SizedBox(height: AppSpacing.space6),
              itemBuilder: (BuildContext context, int i) {
                final TransactionDayGroup group = state.groups[i];
                return TransactionGroup(
                  group: group,
                  categoriesById: categoriesById,
                  fundsById: fundsById,
                  currency: currency,
                  myName: state.myName,
                  partnerName: state.partnerName,
                  today: state.today,
                  receiptIds: state.receiptIds,
                  onTap: (t) => showAddTransactionSheet(
                    context,
                    prefill: AddTransactionPrefill.existing(t),
                  ),
                  onDelete: cubit.deleteTransaction,
                );
              },
            ),
          ),
      ],
    );
  }
}

String? _initial(String? name) =>
    name == null || name.isEmpty ? null : upperCase(name.characters.first);
