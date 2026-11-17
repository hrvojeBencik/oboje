import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/recurring_cubit.dart';
import '../bloc/recurring_state.dart';
import 'recurring_form_sheet.dart';

/// `RecurringScreen`'s header "+" action: opens `RecurringFormSheet` with
/// the categories/funds already loaded by `RecurringCubit`. Disabled
/// until the first `RecurringLoaded` state arrives, mirroring
/// `FinanceAddButton` (finance_add_button.dart).
class RecurringAddButton extends StatelessWidget {
  const RecurringAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RecurringCubit, RecurringState>(
      builder: (BuildContext context, RecurringState state) {
        final RecurringLoaded? loaded = state is RecurringLoaded ? state : null;
        return SizedBox(
          width: AppSizing.tapTarget,
          height: AppSizing.tapTarget,
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.add),
            onPressed: loaded == null
                ? null
                : () {
                    AppHaptics.tap();
                    showRecurringFormSheet(
                      context,
                      categories: loaded.categories,
                      funds: loaded.funds,
                      partnerName: loaded.partnerName,
                    );
                  },
          ),
        );
      },
    );
  }
}
