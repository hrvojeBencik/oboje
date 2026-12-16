import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../shared/widgets/app_picker_row.dart';
import '../../../../calendar/domain/device_calendar_source.dart';
import '../../../../calendar/domain/phone_sync/phone_export_status.dart';
import 'phone_export_targets.dart';

/// The picker's choices: "New calendar “Oboje”" (when [offerNew]), then
/// each account's calendars under the account's name.
class PhoneExportPickerOptions extends StatelessWidget {
  const PhoneExportPickerOptions({
    super.key,
    required this.groups,
    required this.selected,
    required this.offerNew,
    required this.localOnly,
    this.hasGoogle = false,
    required this.onSelect,
  });

  final List<PhoneCalendarGroup> groups;
  final PhoneExportTarget selected;
  final bool offerNew;
  final bool localOnly;
  final bool hasGoogle;
  final ValueChanged<PhoneExportTarget> onSelect;

  bool _isSelected(String? id) => switch (selected) {
    NewObojeCalendar() => id == null,
    ExistingCalendar(:final String calendarId) => id == calendarId,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle caption = context.textStyles.caption;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (offerNew) ...[
          AppPickerRow(
            key: const Key('phoneExportNew'),
            label: l10n.phoneExportNewCalendar,
            selected: _isSelected(null),
            leading: Icon(
              Icons.add_circle_outline,
              color: context.colors.accentText,
            ),
            onTap: () => onSelect(const NewObojeCalendar()),
          ),
          Text(
            hasGoogle
                ? l10n.phoneExportNewCalendarNotGoogle
                : localOnly
                ? l10n.phoneExportNewCalendarLocal
                : l10n.phoneExportNewCalendarHint,
            key: const Key('phoneExportNewCaption'),
            style: caption,
          ),
        ],
        for (final PhoneCalendarGroup group in groups) ...[
          const SizedBox(height: AppSpacing.space4),
          Text(group.heading, style: caption),
          for (final DeviceCalendarInfo c in group.calendars)
            AppPickerRow(
              key: ValueKey<String>('phoneExportTarget:${c.id}'),
              label: c.name,
              selected: _isSelected(c.id),
              leading: _Dot(color: c.colorValue),
              onTap: () => onSelect(ExistingCalendar(c.id)),
            ),
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final int? color;

  @override
  Widget build(BuildContext context) {
    final int? value = color;
    return SizedBox.square(
      dimension: AppSizing.icon,
      child: Center(
        child: Container(
          width: AppSpacing.space3,
          height: AppSpacing.space3,
          decoration: BoxDecoration(
            color: value == null ? context.colors.textMuted : Color(value),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
