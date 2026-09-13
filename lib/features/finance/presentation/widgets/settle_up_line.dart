import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_badge.dart';

/// "Luka owes you € 85,20" / "You owe Luka € 85,20" / "Settled up",
/// matching `FinanceTransactions.dc.html`; shared by [SettleUpLine] and
/// `showSettleUpSheet` (settle_up_sheet.dart). [settleUp] is signed from
/// the current user's perspective (`MonthSummary.settleUp`).
String settleUpLabel(
  AppLocalizations l10n,
  int settleUp,
  String currency,
  String? partnerName,
) {
  if (settleUp == 0) return l10n.settledUp;
  final String partner = partnerName ?? '';
  final String amount = formatMoney(settleUp.abs(), currency: currency);
  return settleUp > 0
      ? l10n.settleUpOwesYou(partner, amount)
      : l10n.settleUpYouOwe(partner, amount);
}

/// The badge + "Settle up" action row under the month total, matching
/// `FinanceTransactions.dc.html`. [settleUp] is signed from the current
/// user's perspective (`MonthSummary.settleUp`): positive means the
/// partner owes them, negative the reverse, zero shows "Settled up" with
/// no action.
class SettleUpLine extends StatelessWidget {
  const SettleUpLine({
    super.key,
    required this.settleUp,
    required this.currency,
    required this.partnerName,
    required this.onSettle,
  });

  final int settleUp;
  final String currency;
  final String? partnerName;
  final VoidCallback onSettle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = settleUpLabel(l10n, settleUp, currency, partnerName);
    if (settleUp == 0) return AppBadge(label: text);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSizes.s8,
      children: [
        AppBadge(label: text),
        GestureDetector(
          onTap: onSettle,
          child: Text(
            l10n.settleUpAction,
            style: AppTextStyles.caption.copyWith(color: AppColors.finance),
          ),
        ),
      ],
    );
  }
}
