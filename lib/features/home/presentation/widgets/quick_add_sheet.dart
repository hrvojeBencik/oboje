import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import 'quick_add_row.dart';

/// Which shortcut the user tapped in [showQuickAddSheet], or `null` if
/// the sheet was dismissed (swipe, tap outside) without tapping one.
enum QuickAddAction {
  /// "Expense" — opens `AddTransactionSheet`.
  expense,

  /// "List item" — chains into `QuickAddItemSheet`.
  listItem,

  /// "Event" — chains into `AddEventSheet`.
  event,
}

/// Opens the quick-add sheet with the three shortcuts from the FabMenu
/// mockup: expense, list item, event. Each pops with its
/// [QuickAddAction] so the caller can chain into the right sheet.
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
          iconBackground: context.colors.accentSoft,
          iconColor: context.colors.accentText,
          label: l10n.quickAddExpense,
          hint: l10n.quickAddExpenseHint,
          onTap: () => Navigator.of(context).pop(QuickAddAction.expense),
        ),
        QuickAddRow(
          icon: Icons.checklist_rounded,
          iconBackground: context.colors.surfaceAlt,
          iconColor: context.colors.text,
          label: l10n.quickAddListItem,
          hint: l10n.quickAddListItemHint,
          onTap: () => Navigator.of(context).pop(QuickAddAction.listItem),
        ),
        QuickAddRow(
          icon: Icons.calendar_today_outlined,
          iconBackground: context.colors.accentSoft,
          iconColor: context.colors.accentText,
          label: l10n.quickAddEvent,
          hint: l10n.quickAddEventHint,
          onTap: () => Navigator.of(context).pop(QuickAddAction.event),
        ),
      ],
    ),
  );
}
