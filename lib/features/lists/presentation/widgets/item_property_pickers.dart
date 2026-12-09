import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/calendar_days.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import 'assignee_picker_row.dart';

// The small pickers behind the chips of the item editor. Each is a bottom
// sheet that applies the choice through a callback and closes itself.

/// The quick due-date choices, as plain dates (local midnight).
class DueDatePresets {
  const DueDatePresets._({
    required this.today,
    required this.tomorrow,
    required this.weekend,
    required this.nextWeek,
  });

  /// Presets relative to [now]: today, tomorrow, the coming Saturday (today
  /// itself on a Saturday or Sunday) and the coming Monday.
  factory DueDatePresets.of(DateTime now) {
    final DateTime today = DateTime(now.year, now.month, now.day);
    DateTime plus(int days) =>
        DateTime(today.year, today.month, today.day + days);
    final int toSaturday = today.weekday >= DateTime.saturday
        ? 0
        : DateTime.saturday - today.weekday;
    return DueDatePresets._(
      today: today,
      tomorrow: plus(1),
      weekend: plus(toSaturday),
      nextWeek: plus(8 - today.weekday),
    );
  }

  final DateTime today;
  final DateTime tomorrow;
  final DateTime weekend;
  final DateTime nextWeek;
}

/// Whether [a] and [b] fall on the same calendar day.
bool isSameDate(DateTime a, DateTime b) => isSameCalendarDay(a, b);

/// One tappable option in a picker sheet, with a tick when [selected].
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.onTap,
    this.detail,
    this.selected = false,
  });

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return InkWell(
      onTap: () {
        AppHaptics.selection();
        onTap();
      },
      borderRadius: BorderRadius.circular(AppRadius.radiusSm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space3),
          child: Row(
            children: [
              Expanded(child: Text(label, style: context.textStyles.label)),
              if (detail != null)
                Text(detail!, style: context.textStyles.caption),
              if (selected) ...[
                const SizedBox(width: AppSpacing.space2),
                Icon(Icons.check, size: AppSizing.icon, color: c.accent),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Due date: Today, Tomorrow, This weekend, Next week, the calendar, and
/// (while one is set) "No due date". [onChanged] gets the chosen date, or
/// `null` to clear.
Future<void> showDueDatePicker(
  BuildContext context, {
  required DateTime? current,
  required ValueChanged<DateTime?> onChanged,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final DueDatePresets presets = DueDatePresets.of(DateTime.now());
  final DateFormat short = DateFormat('EEE d MMM');
  final List<(String, DateTime)> options = [
    (l10n.today, presets.today),
    (l10n.dueTomorrow, presets.tomorrow),
    (l10n.dueThisWeekend, presets.weekend),
    (l10n.dueNextWeek, presets.nextWeek),
  ];
  return AppBottomSheet.show<void>(
    context,
    title: l10n.dueDateTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (String, DateTime) option in options)
            PickerRow(
              key: ValueKey<String>('due-${option.$1}'),
              label: option.$1,
              detail: short.format(option.$2),
              selected: current != null && isSameDate(current, option.$2),
              onTap: () {
                Navigator.of(sheetContext).pop();
                onChanged(option.$2);
              },
            ),
          PickerRow(
            key: const ValueKey<String>('due-calendar'),
            label: l10n.dueCalendar,
            onTap: () {
              Navigator.of(sheetContext).pop();
              unawaited(_pickFromCalendar(context, current, onChanged));
            },
          ),
          if (current != null)
            PickerRow(
              key: const ValueKey<String>('due-none'),
              label: l10n.noDueDate,
              onTap: () {
                Navigator.of(sheetContext).pop();
                onChanged(null);
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> _pickFromCalendar(
  BuildContext context,
  DateTime? current,
  ValueChanged<DateTime?> onChanged,
) async {
  if (!context.mounted) return;
  final DateTime now = DateTime.now();
  final DateTime? picked = await showDatePicker(
    context: context,
    initialDate: current ?? now,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 5),
  );
  if (picked == null) return;
  onChanged(DateTime(picked.year, picked.month, picked.day));
}

/// Assignee: You, the partner, Nobody ([AssigneePickerRow] without its
/// label). Closes on a choice.
Future<void> showAssigneePicker(
  BuildContext context, {
  required String? assignedTo,
  required String? myName,
  required String? partnerName,
  required ValueChanged<String?> onChanged,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.assigneeTitle,
    child: Builder(
      builder: (BuildContext sheetContext) => AssigneePickerRow(
        showLabel: false,
        assignedTo: assignedTo,
        myName: myName,
        partnerName: partnerName,
        onChanged: (String? id) {
          Navigator.of(sheetContext).pop();
          onChanged(id);
        },
      ),
    ),
  );
}

/// Link: one field (the keyboard is expected here, the user just asked to
/// type) that saves as you type; "Done" closes.
Future<void> showLinkPicker(
  BuildContext context, {
  required String initial,
  required ValueChanged<String> onChanged,
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return AppBottomSheet.show<void>(
    context,
    title: l10n.linkTitle,
    child: _LinkEditor(initial: initial, onChanged: onChanged),
  );
}

class _LinkEditor extends StatefulWidget {
  const _LinkEditor({required this.initial, required this.onChanged});

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_LinkEditor> createState() => _LinkEditorState();
}

class _LinkEditorState extends State<_LinkEditor> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.space4,
      children: [
        AppTextField(
          key: const Key('itemLinkField'),
          controller: _controller,
          hint: l10n.linkHint,
          autofocus: true,
          leading: Icon(
            Icons.link,
            color: context.colors.accentText,
            size: AppSizing.iconSmall,
          ),
          onChanged: widget.onChanged,
        ),
        AppButton(
          label: l10n.doneAction,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
