import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/session/currency_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../plus/presentation/plus_gate.dart';
import '../../domain/category_budget.dart';
import '../bloc/category_budgets_cubit.dart';
import 'category_budget_progress_row.dart';
import 'category_budget_sheet.dart';

/// "Category budgets" card under `MonthlyBudgetCard` on the Money tab:
/// shows up to three categories closest to (or over) their limit with
/// progress bars, plus a "See all" link to `CategoriesScreen`. Collapses to
/// nothing when Plus is off or no category has a budget.
class CategoryBudgetsCard extends StatefulWidget {
  const CategoryBudgetsCard({super.key});

  @override
  State<CategoryBudgetsCard> createState() => _CategoryBudgetsCardState();
}

class _CategoryBudgetsCardState extends State<CategoryBudgetsCard>
    with WidgetsBindingObserver {
  late final CategoryBudgetsCubit _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = getIt<CategoryBudgetsCubit>()..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _cubit.refreshIfDateChanged();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_cubit.close());
    super.dispose();
  }

  /// Category budgets are a Plus feature: without Plus (e.g. it lapsed while
  /// the card was on screen) the tap opens the paywall instead.
  Future<void> _openBudgetSheet(
    BuildContext context,
    CategoryBudgetProgress item,
  ) async {
    if (!await requirePlus(context, PlusFeature.budgets)) return;
    if (!context.mounted) return;
    await showCategoryBudgetSheet(context, category: item.category);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryBudgetsCubit, List<CategoryBudgetProgress>>(
      bloc: _cubit,
      builder: (BuildContext context, List<CategoryBudgetProgress> items) {
        return CategoryBudgetsCardView(
          items: items,
          currency: context.partnershipCurrency,
          onSeeAll: () {
            AppHaptics.tap();
            unawaited(context.router.push(const CategoriesRoute()));
          },
          onTapItem: (CategoryBudgetProgress item) {
            AppHaptics.tap();
            unawaited(_openBudgetSheet(context, item));
          },
        );
      },
    );
  }
}

/// Pure presentation of [CategoryBudgetsCard].
class CategoryBudgetsCardView extends StatelessWidget {
  const CategoryBudgetsCardView({
    super.key,
    required this.items,
    required this.currency,
    required this.onSeeAll,
    required this.onTapItem,
  });

  final List<CategoryBudgetProgress> items;
  final String currency;
  final VoidCallback onSeeAll;
  final ValueChanged<CategoryBudgetProgress> onTapItem;

  @override
  Widget build(BuildContext context) {
    final List<CategoryBudgetProgress> visible = items.take(3).toList();
    return AnimatedSize(
      duration: AppMotion.resolve(context, AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      alignment: Alignment.topCenter,
      child: visible.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space3),
              child: _CategoryBudgetsCardBody(
                items: visible,
                currency: currency,
                onSeeAll: onSeeAll,
                onTapItem: onTapItem,
              ),
            ),
    );
  }
}

class _CategoryBudgetsCardBody extends StatelessWidget {
  const _CategoryBudgetsCardBody({
    required this.items,
    required this.currency,
    required this.onSeeAll,
    required this.onTapItem,
  });

  final List<CategoryBudgetProgress> items;
  final String currency;
  final VoidCallback onSeeAll;
  final ValueChanged<CategoryBudgetProgress> onTapItem;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;

    return AppCard(
      key: const Key('categoryBudgetsCard'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space3,
        children: [
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) => Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.categoryBudgetsTitle,
                    style: context.textStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.space2),
                // At large text sizes in long languages neither label may push
                // the other out: "See all" gets at most half the row.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                  child: GestureDetector(
                    key: const Key('categoryBudgetsSeeAll'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onSeeAll,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.space1,
                      ),
                      child: Text(
                        l10n.categoryBudgetsSeeAll,
                        style: context.textStyles.label.copyWith(
                          color: c.accentText,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final CategoryBudgetProgress item in items)
            CategoryBudgetProgressRow(
              progress: item,
              currency: currency,
              onTap: () => onTapItem(item),
            ),
        ],
      ),
    );
  }
}
