import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'settle_up_line.dart';

/// Opens the "Mark as settled" confirmation sheet (spec §5.2): explains
/// the balance, then inserts the balancing transaction via
/// `FinanceCubit.settleUp`. Carries the calling `FinanceCubit` across the
/// modal route boundary, matching `showNewListSheet`
/// (../../../lists/presentation/widgets/new_list_sheet.dart).
Future<void> showSettleUpSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final FinanceCubit cubit = context.read<FinanceCubit>();
  return AppBottomSheet.show<void>(
    context,
    title: l10n.settleUpAction,
    child: BlocProvider<FinanceCubit>.value(
      value: cubit,
      child: const _SettleUpSheetBody(),
    ),
  );
}

class _SettleUpSheetBody extends StatelessWidget {
  const _SettleUpSheetBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FinanceState state = context.watch<FinanceCubit>().state;
    final FinanceLoaded? loaded = state is FinanceLoaded ? state : null;
    final String currency = getIt<CurrentPartnership>().currency ?? 'EUR';
    final int settleUp = loaded?.summary.settleUp ?? 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s16,
      children: [
        Text(
          settleUpLabel(l10n, settleUp, currency, loaded?.partnerName),
          style: AppTextStyles.body,
        ),
        if (settleUp != 0)
          Text(
            l10n.settleUpExplain(
              formatMoney(settleUp.abs(), currency: currency),
              settleUp > 0
                  ? (loaded?.partnerName ?? '')
                  : (loaded?.myName ?? l10n.payerMe),
              settleUp > 0
                  ? (loaded?.myName ?? l10n.payerMe)
                  : (loaded?.partnerName ?? ''),
            ),
            style: AppTextStyles.caption,
          ),
        AppButton(
          label: l10n.markSettled,
          variant: AppButtonVariant.finance,
          onPressed: settleUp == 0
              ? null
              : () {
                  unawaited(
                    context.read<FinanceCubit>().settleUp(
                      note: l10n.settleUpNote,
                    ),
                  );
                  Navigator.of(context).pop();
                },
        ),
      ],
    );
  }
}
