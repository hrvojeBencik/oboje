import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Due date row matching `ItemDetail.dc.html`: a muted label, the date
/// (or "No due date"), and a clear "x" affordance once one is set.
/// Tapping the date opens a themed `showDatePicker`.
class DueDatePickerRow extends StatelessWidget {
  const DueDatePickerRow({
    super.key,
    required this.dueDate,
    required this.onChanged,
  });

  final DateTime? dueDate;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? date = dueDate;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.dueDate,
          style: AppTextStyles.label.copyWith(color: AppColors.textMuted),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => _pick(context),
              child: Text(
                date == null
                    ? l10n.noDueDate
                    : DateFormat('d MMM yyyy').format(date.toLocal()),
                style: AppTextStyles.label,
              ),
            ),
            if (date != null) ...[
              const SizedBox(width: AppSizes.s8),
              GestureDetector(
                onTap: () => onChanged(null),
                child: const Icon(
                  Icons.close,
                  size: AppSizes.iconSm,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
