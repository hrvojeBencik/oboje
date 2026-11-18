import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_balance_hero.dart';
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import 'settle_up_sheet.dart';
import '../../../../core/util/locale_case.dart';

/// Month caption ("SEPTEMBER SPEND", with chevrons either side to move
/// months), the 36px spend total and an overflow menu
/// (currently just "Recurring", pushing `RecurringRoute`), matching
/// `FinanceTransactions.dc.html` / `FinanceFunds.dc.html`, under the
/// running-balance hero (`AppBalanceHero`), which does not depend on the
/// month.
class FinanceHeader extends StatelessWidget {
  const FinanceHeader({super.key, required this.state, required this.currency});

  final FinanceLoaded state;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final FinanceCubit cubit = context.read<FinanceCubit>();
    final String monthName = upperCase(DateFormat('LLLL').format(state.month));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space2,
      children: [
        AppBalanceHero(
          balance: state.balance.amount,
          partnerName: state.partnerName ?? l10n.formerPartner,
          currency: currency,
          since: state.balance.since,
          onSettle: () => showSettleUpSheet(
            context,
            balance: state.balance,
            myName: state.myName ?? l10n.payerMe,
            partnerName: state.partnerName ?? l10n.formerPartner,
            currency: currency,
            onConfirm: () => cubit.settleUp(note: l10n.settleUpNote),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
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
            _MonthArrow(
              icon: Icons.donut_large_outlined,
              tooltip: l10n.overviewEntryTitle,
              plusGated: true,
              onPressed: () async {
                if (!await requirePlus(context, PlusFeature.overview)) return;
                if (!context.mounted) return;
                unawaited(
                  context.router.push(
                    SpendingOverviewRoute(initialMonth: state.month),
                  ),
                );
              },
            ),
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
  const _MonthArrow({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.plusGated = false,
  });

  /// Shows the small Plus badge on the corner (a gated entry point).
  final bool plusGated;

  final IconData icon;
  final String? tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizing.tapTarget,
      height: AppSizing.tapTarget,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          IconButton(
            padding: EdgeInsets.zero,
            tooltip: tooltip,
            icon: Icon(icon, color: context.colors.text),
            onPressed: onPressed,
          ),
          if (plusGated)
            const Positioned(
              right: -2,
              bottom: 0,
              child: IgnorePointer(child: PlusBadge()),
            ),
        ],
      ),
    );
  }
}
