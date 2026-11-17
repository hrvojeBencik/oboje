import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'add_transaction_sheet.dart';
import 'fund_form_sheet.dart';

/// The header's "+" action: adds a transaction on the Transactions
/// segment, opens `FundFormSheet` on the Funds segment. Disabled (no
/// segment known yet) before the first `FinanceLoaded` state arrives.
class FinanceAddButton extends StatelessWidget {
  const FinanceAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FinanceCubit, FinanceState, FinanceSegment?>(
      selector: (FinanceState state) =>
          state is FinanceLoaded ? state.segment : null,
      builder: (BuildContext context, FinanceSegment? segment) {
        return SizedBox(
          width: AppSizing.tapTarget,
          height: AppSizing.tapTarget,
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add),
            onPressed: segment == null
                ? null
                : () {
                    AppHaptics.tap();
                    segment == FinanceSegment.funds
                        ? showFundFormSheet(context)
                        : showAddTransactionSheet(context);
                  },
          ),
        );
      },
    );
  }
}
