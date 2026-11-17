import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_chip.dart';

/// Date-picker chip matching `AddExpense.dc.html`: shows "Today" for
/// today's date, otherwise a short formatted date; tapping opens a
/// themed `showDatePicker`.
class DateChip extends StatelessWidget {
  const DateChip({super.key, required this.date, required this.onChanged});

  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  bool get _isToday {
    final DateTime now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      AppHaptics.selection();
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppChip(
      icon: const Icon(
        Icons.calendar_today_outlined,
        size: AppSizing.iconSmall,
      ),
      label: _isToday ? l10n.today : DateFormat('d MMM').format(date),
      onTap: () => _pick(context),
    );
  }
}
