import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/category.dart';
import '../bloc/categories_cubit.dart';
import 'category_dialogs.dart';
import 'category_monogram.dart';

/// One row in `CategoriesScreen`'s Expense/Income group: a monogram,
/// the name, tap-to-rename, and swipe-to-delete. A delete refused with
/// `FinanceFailure('category_in_use')` springs the row back and shows
/// [AppLocalizations.categoryInUse] instead of removing it (see
/// `confirmDismiss`).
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
    final bool deleted = await cubit.deleteCategory(category.id);
    if (!context.mounted) return deleted;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(deleted ? l10n.categoryDeleted : l10n.categoryInUse),
      ),
    );
    return deleted;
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
