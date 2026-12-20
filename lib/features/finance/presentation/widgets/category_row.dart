import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/plus/plus_status.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../shared/widgets/app_swipe_to_delete.dart';
import '../../domain/category_budget.dart';
import '../../domain/entities/category.dart';
import '../../domain/monthly_budget.dart';
import '../bloc/categories_cubit.dart';
import 'category_actions_sheet.dart';
import 'category_monogram.dart';

/// One row in `CategoriesScreen`'s Expense/Income group: monogram, name,
/// optional monthly budget bar (expense categories), tap for the action sheet
/// (Rename, Set budget, Delete) and swipe-to-delete with Undo.
class CategoryRow extends StatelessWidget {
  const CategoryRow({
    super.key,
    required this.category,
    this.spentMinor = 0,
    this.showDivider = true,
  });

  final Category category;
  final int spentMinor;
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
        content: AppSnackBarContent(
          message: l10n.categoryDeleted,
          drain: undoSnackBarDuration(CategoriesCubit.undoDelay),
        ),
        duration: undoSnackBarDuration(CategoriesCubit.undoDelay),
        persist: false,
        action: SnackBarAction(label: l10n.undo, onPressed: cubit.undoDelete),
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final int? budget = category.kind == CategoryKind.expense
        ? category.monthlyBudgetMinor
        : null;
    final CategoryBudgetProgress? progress = (budget != null && budget > 0)
        ? CategoryBudgetProgress(
            category: category,
            limit: budget,
            spent: spentMinor,
          )
        : null;

    return Column(
      children: [
        AppSwipeToDelete(
          key: ValueKey(category.id),
          confirmDismiss: () => _delete(context),
          child: InkWell(
            onTap: () => showCategoryActionsSheet(
              context,
              category: category,
              onDelete: () => _delete(context),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space3,
              ),
              child: Row(
                children: [
                  CategoryMonogram(name: category.name),
                  const SizedBox(width: AppSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(category.name, style: context.textStyles.label),
                        if (progress != null)
                          // Budgets are Plus: without it the bar stays hidden.
                          ValueListenableBuilder<PlusStatus>(
                            valueListenable: getIt<PlusAccess>().listenable,
                            builder: (BuildContext context, _, _) =>
                                getIt<PlusAccess>().allows(PlusFeature.budgets)
                                ? _CategoryBudgetTrack(progress: progress)
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: AppSizing.iconSmall,
                    color: context.colors.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: context.colors.line),
      ],
    );
  }
}

class _CategoryBudgetTrack extends StatelessWidget {
  const _CategoryBudgetTrack({required this.progress});

  final CategoryBudgetProgress progress;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String currency = context.partnershipCurrency;
    final Color color = switch (progress.tone) {
      MonthlyBudgetTone.normal => c.accent,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    final Color captionColor = switch (progress.tone) {
      MonthlyBudgetTone.normal => c.textMuted,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };

    return Padding(
      key: Key('categoryRowBudget:${progress.category.id}'),
      padding: const EdgeInsets.only(top: AppSpacing.space1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.space1,
        children: [
          AppTabularText(
            l10n.budgetOf(
              formatMoney(progress.spent, currency: currency),
              formatMoney(progress.limit, currency: currency),
            ),
            style: context.textStyles.caption.copyWith(color: captionColor),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
            child: SizedBox(
              height: AppSpacing.space1,
              width: double.infinity,
              child: ColoredBox(
                color: c.surfaceAlt,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress.fraction),
                  duration: context.motion(AppMotion.durationSlow),
                  curve: AppMotion.easeStandard,
                  builder: (BuildContext context, double v, _) =>
                      FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: v,
                        child: ColoredBox(color: color),
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
