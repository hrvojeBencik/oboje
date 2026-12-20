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
import '../bloc/finance_cubit.dart';
import '../bloc/finance_state.dart';
import '../../../../core/util/locale_case.dart';

/// Month caption ("SEPTEMBER SPEND", with chevrons either side to move
/// months), the Plus-gated overview entry and the 36px spend total,
/// matching `FinanceTransactions.dc.html` / `FinanceFunds.dc.html`. The
/// spend total leads the Money tab.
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
              right: 5,
              top: 5,
              child: IgnorePointer(child: PlusBadge.mark()),
            ),
        ],
      ),
    );
  }
}
