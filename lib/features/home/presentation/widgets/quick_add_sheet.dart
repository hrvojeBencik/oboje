import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import 'quick_add_row.dart';

/// Opens the quick-add sheet with the three shortcuts from the FabMenu
/// mockup: expense, list item, event.
Future<void> showQuickAddSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.quickAddTitle,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        QuickAddRow(
          icon: Icons.account_balance_wallet_outlined,
          iconBackground: AppColors.financeSoft,
          iconColor: AppColors.finance,
          label: l10n.quickAddExpense,
          hint: l10n.quickAddExpenseHint,
        ),
        QuickAddRow(
          icon: Icons.checklist_rounded,
          iconBackground: AppColors.surfaceAlt,
          iconColor: AppColors.textPrimary,
          label: l10n.quickAddListItem,
          hint: l10n.quickAddListItemHint,
        ),
        QuickAddRow(
          icon: Icons.calendar_today_outlined,
          iconBackground: AppColors.accentSoft,
          iconColor: AppColors.accentText,
          label: l10n.quickAddEvent,
          hint: l10n.quickAddEventHint,
        ),
      ],
    ),
  );
}
