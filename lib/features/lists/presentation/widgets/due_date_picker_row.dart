import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// Due date row matching `ItemDetail.dc.html`: a muted label, the date
/// (or "No due date"), and a clear "x" affordance once one is set. The
/// whole row is an opaque, >=44px tap target that opens a themed
/// `showDatePicker`; the trailing "x" is a separate, nested opaque
/// target that wins over the row's own tap (Flutter resolves overlapping
/// gesture detectors to the most specific/innermost one), so tapping it
/// clears the date instead of reopening the picker.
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
    if (picked != null) {
      AppHaptics.selection();
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime? date = dueDate;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pick(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.dueDate,
              style: context.textStyles.label.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  date == null
                      ? l10n.noDueDate
                      : DateFormat('d MMM yyyy').format(date.toLocal()),
                  style: context.textStyles.label,
                ),
                if (date != null) ...[
                  const SizedBox(width: AppSpacing.space1),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(null),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space2),
                      child: Icon(
                        Icons.close,
                        size: AppSizing.iconSmall,
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
