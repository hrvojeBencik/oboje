import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/locale_case.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_picker_row.dart';
import '../../domain/receipt_month_group.dart';

/// Opens a bottom sheet listing "All months" plus every calendar month that
/// has receipt photos (newest first).
Future<void> showReceiptMonthPickerSheet(
  BuildContext context, {
  required List<DateTime> months,
  required DateTime? selectedMonth,
  required ValueChanged<DateTime?> onSelected,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.receiptsMonthPickerTitle,
    child: _MonthPickerBody(
      months: months,
      selectedMonth: selectedMonth,
      onSelected: onSelected,
    ),
  );
}

class _MonthPickerBody extends StatelessWidget {
  const _MonthPickerBody({
    required this.months,
    required this.selectedMonth,
    required this.onSelected,
  });

  final List<DateTime> months;
  final DateTime? selectedMonth;
  final ValueChanged<DateTime?> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).languageCode;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppPickerRow(
              key: const Key('receiptMonth_all'),
              label: l10n.receiptsAllMonths,
              selected: selectedMonth == null,
              onTap: () {
                onSelected(null);
                Navigator.of(context).pop();
              },
            ),
            for (final DateTime m in months)
              AppPickerRow(
                key: Key('receiptMonth_${m.year}_${m.month}'),
                label: _monthLabel(m, locale),
                selected:
                    selectedMonth != null &&
                    monthBucket(selectedMonth!) == monthBucket(m),
                onTap: () {
                  onSelected(m);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  static String _monthLabel(DateTime month, String locale) {
    final String raw = DateFormat('LLLL yyyy', locale).format(month);
    if (raw.isEmpty) return raw;
    return '${upperCase(raw.characters.first)}${raw.substring(1)}';
  }
}
