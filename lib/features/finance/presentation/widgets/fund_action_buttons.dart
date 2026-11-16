import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_prefill.dart';
import '../bloc/add_transaction_state.dart';
import 'add_transaction_sheet.dart';

/// Deposit / Withdraw, matching `FundDetail.dc.html`: both open
/// `AddTransactionSheet` with `AddTransactionType.fund` and [fund]
/// preselected; Withdraw also pins `fixedType` to
/// `TransactionType.fundWithdrawal` so the sheet can't submit a deposit
/// instead, and `AddTransactionCubit.submit` refuses one exceeding the
/// fund's balance (`FinanceFailure('insufficient_funds')`).
class FundActionButtons extends StatelessWidget {
  const FundActionButtons({super.key, required this.fund});

  final Fund fund;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      spacing: AppSpacing.space3,
      children: [
        Expanded(
          child: AppButton(
            label: l10n.deposit,
            variant: AppButtonVariant.finance,
            onPressed: () => showAddTransactionSheet(
              context,
              prefill: AddTransactionPrefill(
                fundId: fund.id,
                initialType: AddTransactionType.fund,
              ),
            ),
          ),
        ),
        Expanded(
          child: AppButton(
            label: l10n.withdraw,
            variant: AppButtonVariant.secondary,
            onPressed: () => showAddTransactionSheet(
              context,
              prefill: AddTransactionPrefill(
                fundId: fund.id,
                initialType: AddTransactionType.fund,
                fixedType: TransactionType.fundWithdrawal,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
