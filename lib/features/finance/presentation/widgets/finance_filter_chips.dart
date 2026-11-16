import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../domain/entities/category.dart';

/// "All" + one chip per category, matching the filter row in
/// `FinanceTransactions.dc.html`. `null` selects "All".
class FinanceFilterChips extends StatelessWidget {
  const FinanceFilterChips({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelect,
  });

  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      height: AppSizing.buttonSmall,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (BuildContext _, int _) =>
            const SizedBox(width: AppSpacing.space2),
        itemBuilder: (BuildContext context, int i) {
          if (i == 0) {
            return AppChip(
              label: l10n.filterAll,
              selected: selectedCategoryId == null,
              onTap: () => onSelect(null),
            );
          }
          final Category category = categories[i - 1];
          return AppChip(
            label: category.name,
            selected: category.id == selectedCategoryId,
            onTap: () => onSelect(category.id),
          );
        },
      ),
    );
  }
}
