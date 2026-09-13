import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../domain/entities/category.dart';
import '../bloc/categories_cubit.dart';
import 'category_dialogs.dart';
import 'category_monogram.dart';

/// One row in `CategoriesScreen`'s Expense/Income group: a monogram,
/// the name, tap-to-rename, and swipe-to-delete. A delete refused with
/// `FinanceFailure('category_in_use')` springs the row back and shows
/// [AppLocalizations.categoryInUse] instead of removing it; an
/// unreferenced category is deleted with a 6s "Undo" SnackBar, same
/// pattern as `RecurringCubit`'s delete-with-undo (see `confirmDismiss`
/// / `CategoriesCubit.deleteCategory`).
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.category,
    this.showDivider = true,
  });

  final Category category;
  final bool showDivider;

  Future<bool> _delete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CategoriesCubit cubit = context.read<CategoriesCubit>();
    final bool deleted = await cubit.deleteCategory(category);
    if (!context.mounted) return deleted;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    if (!deleted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.categoryInUse), persist: false),
      );
      return false;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.categoryDeleted),
        duration: undoSnackBarDuration(CategoriesCubit.undoDelay),
        // See `PurchaseToExpenseBridge`'s identical `persist: false` for
        // why a SnackBar with an action needs this to still auto-dismiss
        // on `duration`.
        persist: false,
        action: SnackBarAction(label: l10n.undo, onPressed: cubit.undoDelete),
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Dismissible(
          key: ValueKey(category.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (_) => _delete(context),
          background: const _DeleteBackground(),
          child: InkWell(
            onTap: () => showRenameCategoryDialog(context, category),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.s16,
                vertical: 14,
              ),
              child: Row(
                children: [
                  CategoryMonogram(name: category.name),
                  const SizedBox(width: AppSizes.s12),
                  Expanded(
                    child: Text(category.name, style: AppTextStyles.label),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    size: AppSizes.iconSm,
                    color: AppColors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSizes.s24),
      color: AppColors.dangerSoft,
      child: const Icon(Icons.delete_outline, color: AppColors.danger),
    );
  }
}
