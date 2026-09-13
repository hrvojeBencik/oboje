import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'settle_up_line.dart';
import 'settle_up_sheet.dart';

/// Month caption ("SEPTEMBER SPEND", with chevrons either side to move
/// months), the 36px spend total and [SettleUpLine], matching
/// `FinanceTransactions.dc.html` / `FinanceFunds.dc.html`.
class FinanceHeader extends StatelessWidget {
  const FinanceHeader({super.key, required this.state, required this.currency});

  final FinanceLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FinanceCubit cubit = context.read<FinanceCubit>();
    final String monthName = DateFormat('MMMM')
        .format(state.month)
        .toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSizes.s8,
      children: [
        Row(
          children: [
            _MonthArrow(
              icon: Icons.chevron_left,
              onPressed: cubit.previousMonth,
            ),
            Expanded(
              child: Text(
                l10n.monthSpend(monthName),
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
            ),
            _MonthArrow(icon: Icons.chevron_right, onPressed: cubit.nextMonth),
          ],
        ),
        Text(
          formatMoney(state.summary.spend, currency: currency),
          style: AppTextStyles.amount(36),
        ),
        SettleUpLine(
          settleUp: state.summary.settleUp,
          currency: currency,
          partnerName: state.partnerName,
          onSettle: () => showSettleUpSheet(context),
        ),
      ],
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.tapTarget,
      height: AppSizes.tapTarget,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: AppColors.textPrimary),
        onPressed: onPressed,
      ),
    );
  }
}
