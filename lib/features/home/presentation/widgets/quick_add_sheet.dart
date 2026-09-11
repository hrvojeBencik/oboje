import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import 'quick_add_row.dart';

/// Which shortcut the user tapped in [showQuickAddSheet], or `null` if
/// the sheet was dismissed (swipe, tap outside) without tapping one.
enum QuickAddAction {
  /// "List item" — the only shortcut that's built so far.
  listItem,
}

/// Opens the quick-add sheet with the three shortcuts from the FabMenu
/// mockup: expense, list item, event. Expense and Event are disabled
/// (M3/M4); List item pops with [QuickAddAction.listItem] so the caller
/// can chain into `QuickAddItemSheet`.
Future<QuickAddAction?> showQuickAddSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<QuickAddAction>(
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
          hint: l10n.comingSoon,
          enabled: false,
        ),
        QuickAddRow(
          icon: Icons.checklist_rounded,
          iconBackground: AppColors.surfaceAlt,
          iconColor: AppColors.textPrimary,
          label: l10n.quickAddListItem,
          hint: l10n.quickAddListItemHint,
          onTap: () => Navigator.of(context).pop(QuickAddAction.listItem),
        ),
        QuickAddRow(
          icon: Icons.calendar_today_outlined,
          iconBackground: AppColors.accentSoft,
          iconColor: AppColors.accentText,
          label: l10n.quickAddEvent,
          hint: l10n.comingSoon,
          enabled: false,
        ),
      ],
    ),
  );
}
