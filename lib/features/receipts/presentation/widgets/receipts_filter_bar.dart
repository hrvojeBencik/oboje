import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../finance/domain/entities/category.dart';
import 'receipt_month_picker_sheet.dart';

/// Horizontally scrollable filter chips for the receipt archive:
/// Month picker chip + "All" category chip + one chip per used category.
class ReceiptsFilterBar extends StatelessWidget {
  const ReceiptsFilterBar({
    super.key,
    required this.categories,
    required this.months,
    required this.selectedCategoryId,
    required this.selectedMonth,
    required this.onCategorySelected,
    required this.onMonthSelected,
  });

  final List<Category> categories;
  final List<DateTime> months;
  final String? selectedCategoryId;
  final DateTime? selectedMonth;
  final ValueChanged<String?> onCategorySelected;
  final ValueChanged<DateTime?> onMonthSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).languageCode;
    final String monthLabel = selectedMonth == null
        ? l10n.receiptsAllMonths
        : DateFormat('MMM yyyy', locale).format(selectedMonth!);

    return SizedBox(
      height: AppSizing.buttonSmall,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: AppSpacing.space2,
          children: [
            AppChip(
              key: const Key('receiptsMonthChip'),
              icon: const Icon(Icons.calendar_month_outlined),
              label: monthLabel,
              selected: selectedMonth != null,
              onTap: () => showReceiptMonthPickerSheet(
                context,
                months: months,
                selectedMonth: selectedMonth,
                onSelected: onMonthSelected,
              ),
            ),
            AppChip(
              key: const Key('receiptsCategoryAllChip'),
              label: l10n.filterAll,
              selected: selectedCategoryId == null,
              onTap: () => onCategorySelected(null),
            ),
            for (final Category category in categories)
              AppChip(
                key: Key('receiptsCategory_${category.id}'),
                label: category.name,
                selected: category.id == selectedCategoryId,
                onTap: () => onCategorySelected(category.id),
              ),
          ],
        ),
      ),
    );
  }
}
