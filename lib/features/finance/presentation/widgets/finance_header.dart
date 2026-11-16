import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'settle_up_line.dart';
import 'settle_up_sheet.dart';

/// Month caption ("SEPTEMBER SPEND", with chevrons either side to move
/// months), the 36px spend total, [SettleUpLine] and an overflow menu
/// (currently just "Recurring", pushing `RecurringRoute`), matching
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
      spacing: AppSpacing.space2,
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
                style: context.textStyles.caption,
              ),
            ),
            _MonthArrow(icon: Icons.chevron_right, onPressed: cubit.nextMonth),
            const _FinanceOverflowMenu(),
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppAmountText(
            formatMoney(state.summary.spend, currency: currency),
          ),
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

/// `FinanceHeader`'s overflow menu: currently just "Recurring", pushing
/// `RecurringScreen`. Mirrors `FundDetailMenu`'s `PopupMenuButton` style
/// (../../../finance/presentation/widgets/fund_detail_menu.dart).
class _FinanceOverflowMenu extends StatelessWidget {
  const _FinanceOverflowMenu();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert, color: context.colors.text),
      onSelected: (String value) {
        if (value == 'recurring') {
          context.router.push(const RecurringRoute());
        }
      },
      itemBuilder: (BuildContext _) => [
        PopupMenuItem(value: 'recurring', child: Text(l10n.menuRecurring)),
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
      width: AppSizing.tapTarget,
      height: AppSizing.tapTarget,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: context.colors.text),
        onPressed: onPressed,
      ),
    );
  }
}
