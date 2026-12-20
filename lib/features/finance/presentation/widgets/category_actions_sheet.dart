import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../../plus/presentation/widgets/plus_badge.dart';
import '../../domain/entities/category.dart';
import 'category_budget_sheet.dart';
import 'category_dialogs.dart';

/// Opens the action sheet for a category row: Rename, Set/Edit monthly budget
/// (expense categories only, Plus-gated) and Delete.
Future<void> showCategoryActionsSheet(
  BuildContext context, {
  required Category category,
  required Future<bool> Function() onDelete,
}) async {
  final _CategoryAction? action = await AppBottomSheet.show<_CategoryAction>(
    context,
    title: category.name,
    child: _CategoryActionsList(category: category),
  );
  if (!context.mounted || action == null) return;
  switch (action) {
    case _CategoryAction.rename:
      await showRenameCategoryDialog(context, category);
    case _CategoryAction.budget:
      if (!await requirePlus(context, PlusFeature.budgets)) return;
      if (!context.mounted) return;
      await showCategoryBudgetSheet(context, category: category);
    case _CategoryAction.delete:
      unawaited(onDelete());
  }
}

enum _CategoryAction { rename, budget, delete }

class _CategoryActionsList extends StatelessWidget {
  const _CategoryActionsList({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isExpense = category.kind == CategoryKind.expense;
    final bool hasBudget = category.monthlyBudgetMinor != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActionRow(
          key: const Key('categoryActionRename'),
          icon: Icons.edit_outlined,
          label: l10n.categoryActionRename,
          onTap: () => Navigator.of(context).pop(_CategoryAction.rename),
        ),
        if (isExpense)
          _ActionRow(
            key: const Key('categoryActionBudget'),
            icon: Icons.account_balance_wallet_outlined,
            label: hasBudget
                ? l10n.categoryActionEditBudget
                : l10n.categoryActionSetBudget,
            trailing: const PlusBadge(),
            onTap: () => Navigator.of(context).pop(_CategoryAction.budget),
          ),
        _ActionRow(
          key: const Key('categoryActionDelete'),
          icon: Icons.delete_outline,
          label: l10n.categoryActionDelete,
          destructive: true,
          onTap: () => Navigator.of(context).pop(_CategoryAction.delete),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final Color color = destructive
        ? context.colors.negative
        : context.colors.text;
    return Semantics(
      button: true,
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        builder: (BuildContext context, AppPressState _) => Container(
          constraints: const BoxConstraints(minHeight: AppSizing.field),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
          child: Row(
            children: [
              Icon(icon, size: AppSizing.icon, color: color),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Text(
                  label,
                  style: context.textStyles.label.copyWith(color: color),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
