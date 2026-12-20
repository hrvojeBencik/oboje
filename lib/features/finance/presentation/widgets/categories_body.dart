import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../domain/entities/category.dart';
import '../bloc/categories_cubit.dart';
import '../bloc/categories_state.dart';
import 'category_row.dart';

/// Loading/error/loaded switch for `CategoriesScreen`, grouping the
/// loaded categories into Expense/Income sections (spec Task 4).
class CategoriesBody extends StatelessWidget {
  const CategoriesBody({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (BuildContext context, CategoriesState state) {
        return switch (state) {
          CategoriesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          CategoriesError() => Center(child: Text(l10n.genericError)),
          CategoriesLoaded(:final categories, :final spentByCategory) =>
            _CategoriesList(
              categories: categories,
              spentByCategory: spentByCategory,
            ),
        };
      },
    );
  }
}

class _CategoriesList extends StatelessWidget {
  const _CategoriesList({
    required this.categories,
    required this.spentByCategory,
  });

  final List<Category> categories;
  final Map<String, int> spentByCategory;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Category> expense = [
      for (final Category c in categories)
        if (c.kind == CategoryKind.expense && !c.isSystem) c,
    ];
    final List<Category> income = [
      for (final Category c in categories)
        if (c.kind == CategoryKind.income && !c.isSystem) c,
    ];
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.space6),
      children: [
        AppSectionHeader(title: l10n.kindExpense),
        const SizedBox(height: AppSpacing.space2),
        _CategoryGroupCard(
          categories: expense,
          spentByCategory: spentByCategory,
        ),
        const SizedBox(height: AppSpacing.space6),
        AppSectionHeader(title: l10n.kindIncome),
        const SizedBox(height: AppSpacing.space2),
        _CategoryGroupCard(
          categories: income,
          spentByCategory: spentByCategory,
        ),
      ],
    );
  }
}

class _CategoryGroupCard extends StatelessWidget {
  const _CategoryGroupCard({
    required this.categories,
    required this.spentByCategory,
  });

  final List<Category> categories;
  final Map<String, int> spentByCategory;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final int count = categories.length;
    return AppCard(
      child: Column(
        children: [
          for (int i = 0; i < count; i++)
            CategoryRow(
              category: categories[i],
              spentMinor: spentByCategory[categories[i].id] ?? 0,
              showDivider: i < count - 1,
            ),
        ],
      ),
    );
  }
}
