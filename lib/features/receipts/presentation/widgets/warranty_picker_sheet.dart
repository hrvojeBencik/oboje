import 'package:flutter/material.dart';

import '../../../../core/db/date_only.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_picker_row.dart';
import '../../domain/warranty_presets.dart';

/// Callback carrying the chosen warranty date (or `null` when removed) and
/// which preset produced it.
typedef WarrantySelected = void Function(
  DateTime? until,
  WarrantyPreset? preset,
);

/// Opens the warranty picker bottom sheet for an expense dated [expenseDate]:
/// 1 / 2 / 3 year presets counted from [expenseDate], a custom calendar date,
/// and Remove when [current] is set.
Future<void> showWarrantyPickerSheet(
  BuildContext context, {
  required DateTime expenseDate,
  required DateTime? current,
  required WarrantySelected onSelected,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.warrantyPickerTitle,
    child: _WarrantyPickerBody(
      expenseDate: expenseDate,
      current: current,
      onSelected: onSelected,
    ),
  );
}

class _WarrantyPickerBody extends StatelessWidget {
  const _WarrantyPickerBody({
    required this.expenseDate,
    required this.current,
    required this.onSelected,
  });

  final DateTime expenseDate;
  final DateTime? current;
  final WarrantySelected onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(WarrantyPreset, String)> presets = <(WarrantyPreset, String)>[
      (WarrantyPreset.oneYear, l10n.warrantyPreset1Year),
      (WarrantyPreset.twoYears, l10n.warrantyPreset2Years),
      (WarrantyPreset.threeYears, l10n.warrantyPreset3Years),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (WarrantyPreset preset, String label) in presets)
          _presetRow(context, preset, label),
        AppPickerRow(
          key: const Key('warrantyPickDateRow'),
          label: l10n.warrantyPickDate,
          selected:
              current != null &&
              matchingWarrantyPreset(expenseDate, current!) ==
                  WarrantyPreset.custom,
          trailing: Icons.chevron_right,
          onTap: () => _pickCustomDate(context),
        ),
        if (current != null)
          AppPickerRow(
            key: const Key('warrantyRemoveRow'),
            leading: Icon(
              Icons.close,
              size: AppSizing.icon,
              color: context.colors.negative,
            ),
            label: l10n.warrantyRemove,
            selected: false,
            onTap: () {
              onSelected(null, null);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }

  Widget _presetRow(BuildContext context, WarrantyPreset preset, String label) {
    final DateTime date = warrantyDateForPreset(expenseDate, preset)!;
    final bool selected = current != null && isSameCalendarDay(current!, date);
    return AppPickerRow(
      key: Key('warrantyPreset_${preset.analyticsValue}'),
      label: label,
      selected: selected,
      onTap: () {
        onSelected(date, preset);
        Navigator.of(context).pop();
      },
    );
  }

  Future<void> _pickCustomDate(BuildContext context) async {
    final ({DateTime initial, DateTime first, DateTime last}) range =
        customWarrantyPickerRange(expenseDate, current);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: range.initial,
      firstDate: range.first,
      lastDate: range.last,
    );
    if (picked == null) return;
    AppHaptics.selection();
    onSelected(dateOnly(picked), WarrantyPreset.custom);
    if (context.mounted) Navigator.of(context).pop();
  }
}

/// Dates for the custom warranty date picker. The initial date (the current
/// warranty, or two years after the expense) is always inside the range, even
/// when the expense date was moved after the warranty was chosen, because
/// `showDatePicker` asserts on `initialDate` outside `firstDate..lastDate`.
@visibleForTesting
({DateTime initial, DateTime first, DateTime last}) customWarrantyPickerRange(
  DateTime expenseDate,
  DateTime? current,
) {
  final DateTime base = dateOnly(expenseDate);
  final DateTime initial = dateOnly(
    current ?? warrantyDateForPreset(base, WarrantyPreset.twoYears)!,
  );
  final DateTime limit = DateTime(base.year + 30, 12, 31);
  return (
    initial: initial,
    first: initial.isBefore(base) ? initial : base,
    last: initial.isAfter(limit) ? initial : limit,
  );
}
