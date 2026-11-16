import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../bloc/add_transaction_state.dart';

/// Horizontally-scrolling chip row matching `AddExpense.dc.html`:
/// categories (already ordered most-used-first by the cubit) filtered to
/// [type]'s `CategoryKind` for `expense`/`income`, or [funds] instead for
/// `fund`.
class CategoryChipRow extends StatelessWidget {
  const CategoryChipRow({
    super.key,
    required this.type,
    required this.categories,
    required this.funds,
    required this.selectedCategoryId,
    required this.selectedFundId,
    required this.onSelectCategory,
    required this.onSelectFund,
  });

  final AddTransactionType type;
  final List<Category> categories;
  final List<Fund> funds;
  final String? selectedCategoryId;
  final String? selectedFundId;
  final ValueChanged<String> onSelectCategory;
  final ValueChanged<String> onSelectFund;

  @override
  Widget build(BuildContext context) {
    if (type == AddTransactionType.fund) {
      return _row(funds.length, (int i) {
        final Fund fund = funds[i];
        return AppChip(
          label: fund.name,
          selected: fund.id == selectedFundId,
          onTap: () => onSelectFund(fund.id),
        );
      });
    }
    final CategoryKind kind = type == AddTransactionType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final List<Category> visible = [
      for (final Category c in categories)
        if (c.kind == kind && !c.isSystem) c,
    ];
    return _row(visible.length, (int i) {
      final Category category = visible[i];
      return AppChip(
        label: category.name,
        selected: category.id == selectedCategoryId,
        onTap: () => onSelectCategory(category.id),
      );
    });
  }

  Widget _row(int count, Widget Function(int) builder) {
    if (count == 0) return const SizedBox.shrink();
    return SizedBox(
      height: AppSizing.buttonSmall,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: count,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space2),
        itemBuilder: (BuildContext context, int i) => builder(i),
      ),
    );
  }
}
