import '../../../../core/session/currency_scope.dart';

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/plus/plus_feature.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../../../scan/presentation/widgets/scan_list_review_sheet.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../domain/entities/shopping_list.dart';
import '../bloc/list_detail_cubit.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import 'cost_editor_sheet.dart';
import 'log_list_expense.dart';
import '../bloc/list_detail_state.dart';

/// [ListDetailHeader]'s overflow menu: Rename / Delete list, plus the two
/// confirmation dialogs behind them. Split out of `list_detail_header.dart`
/// to keep that file within its line budget.
class ListDetailMenu extends StatelessWidget {
  const ListDetailMenu({super.key, required this.list});

  final ShoppingList list;

  Future<void> _rename(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final TextEditingController controller = TextEditingController(
      text: list.name,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.renameList),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.renameList),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) unawaited(cubit.rename(name));
  }

  Future<void> _editBudget(BuildContext context) async {
    // Existing budgets stay visible; changing one is a Plus feature.
    if (!await requirePlus(context, PlusFeature.budgets)) return;
    if (!context.mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final ({int? amount})? result = await showAmountEditorSheet(
      context,
      title: l10n.budget,
      initial: list.budgetMinor,
      currency: context.partnershipCurrency,
      clearLabel: l10n.budgetRemove,
    );
    if (result != null) unawaited(cubit.setBudget(result.amount));
  }

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteList,
      body: l10n.deleteListConfirm(list.name),
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.deleteList,
    );
    if (!confirmed) return;
    await cubit.deleteList();
    if (context.mounted) unawaited(context.router.maybePop());
  }

  Future<void> _logExpense(BuildContext context) async {
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final ListDetailState state = cubit.state;
    if (state is! ListDetailLoaded) return;
    await logListAsExpense(
      context,
      cubit: cubit,
      list: state.list,
      items: state.items,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz, color: context.colors.text),
      onSelected: (String value) {
        if (value == 'scan') {
          unawaited(
            showScanListFlow(context, listId: list.id, listName: list.name),
          );
        }
        if (value == 'rename') unawaited(_rename(context));
        if (value == 'budget') unawaited(_editBudget(context));
        if (value == 'expense') unawaited(_logExpense(context));
        if (value == 'delete') unawaited(_delete(context));
      },
      itemBuilder: (BuildContext _) => [
        PopupMenuItem(
          value: 'scan',
          child: Row(
            spacing: AppSpacing.space2,
            children: [
              Text(l10n.scanListAction),
              const PlusBadge(),
            ],
          ),
        ),
        PopupMenuItem(value: 'rename', child: Text(l10n.renameList)),
        if (list.type == ListType.complex)
          PopupMenuItem(
            value: 'budget',
            child: Row(
              spacing: AppSpacing.space2,
              children: [
                Text(
                  list.budgetMinor == null ? l10n.budgetSet : l10n.budgetEdit,
                ),
                const PlusBadge(),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'expense',
          enabled: list.totalCount - list.openCount > 0,
          child: Text(l10n.logAsExpense),
        ),
        PopupMenuItem(value: 'delete', child: Text(l10n.deleteList)),
      ],
    );
  }
}
