import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../finance/domain/entities/transaction.dart';
import '../../../finance/presentation/bloc/add_transaction_prefill.dart';
import '../../../finance/presentation/widgets/add_transaction_sheet.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/list_expense_draft.dart';
import '../bloc/list_detail_cubit.dart';

/// Longest note ("Groceries · 12 items") the prefill uses before falling
/// back to the bare list name.
const int kListExpenseNoteMaxLength = 40;

/// The prefill for logging [list]'s ticked [items] as one expense: the sum
/// of their prices (empty when none has one), the list name as the note
/// (with the item count when it stays short), and category hints that
/// pick a groceries/shopping category when the couple has one. Payer and
/// date are the sheet's own defaults (current user, today).
AddTransactionPrefill listExpensePrefill(
  AppLocalizations l10n,
  ShoppingList list,
  Iterable<ListItem> items,
) {
  final ListExpenseDraft draft = ListExpenseDraft.fromItems(items);
  final String withCount = l10n.listExpenseNote(list.name, draft.checkedCount);
  return AddTransactionPrefill(
    amountMinor: draft.amountMinor,
    note: withCount.length <= kListExpenseNoteMaxLength ? withCount : list.name,
    categoryHints: kShoppingCategoryHints,
  );
}

/// Opens the add-expense sheet prefilled from [list]'s ticked items and,
/// once an expense is saved, offers "Clear ticked items" in a SnackBar
/// (which removes them through [ListDetailCubit.clearChecked], so Undo
/// works). Nothing is deleted unless that action is tapped.
Future<void> logListAsExpense(
  BuildContext context, {
  required ListDetailCubit cubit,
  required ShoppingList list,
  required List<ListItem> items,
}) async {
  if (!ListExpenseDraft.fromItems(items).hasChecked) return;
  final AppLocalizations l10n = AppLocalizations.of(context);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final Transaction? saved = await showAddTransactionSheet(
    context,
    prefill: listExpensePrefill(l10n, list, items),
  );
  if (saved == null || cubit.isClosed) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.expenseLogged),
        duration: undoSnackBarDuration(kUndoDelay),
        persist: false,
        action: SnackBarAction(
          label: l10n.clearTickedItems,
          onPressed: () {
            if (!cubit.isClosed) cubit.clearChecked();
          },
        ),
      ),
    );
}
