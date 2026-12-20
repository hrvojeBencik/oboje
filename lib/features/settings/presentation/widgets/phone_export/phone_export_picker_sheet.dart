import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../../core/theme/theme.dart';
import '../../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../../shared/widgets/app_button.dart';
import '../../../../calendar/domain/device_calendar_source.dart';
import '../../../../calendar/domain/phone_sync/phone_export_status.dart';
import 'phone_export_picker_options.dart';
import 'phone_export_targets.dart';

/// Lets the user choose where Oboje's events go: a new "Oboje" calendar
/// first (left out after it [createFailed]), then the phone's writable
/// calendars grouped by account. `null` when dismissed. [preferGoogle]
/// selects the Google calendar first even when [current] is another.
Future<PhoneExportTarget?> showPhoneExportPicker(
  BuildContext context, {
  required List<DeviceCalendarInfo> calendars,
  String? current,
  bool createFailed = false,
  bool preferGoogle = false,
}) {
  final TargetPlatform platform = defaultTargetPlatform;
  PhoneExportTarget initial = defaultPhoneExportTarget(
    calendars,
    platform: platform,
    current: preferGoogle ? null : current,
  );
  if (createFailed && initial is NewObojeCalendar) {
    initial = calendars.isEmpty
        ? initial
        : ExistingCalendar(calendars.first.id);
  }
  return AppBottomSheet.show<PhoneExportTarget>(
    context,
    title: AppLocalizations.of(context).phoneExportPickTitle,
    child: PhoneExportPicker(
      calendars: calendars,
      initial: initial,
      createFailed: createFailed,
      localOnly: platform == TargetPlatform.android,
      hasGoogle: googleExportCalendar(calendars) != null,
    ),
  );
}

class PhoneExportPicker extends StatefulWidget {
  const PhoneExportPicker({
    super.key,
    required this.calendars,
    required this.initial,
    required this.createFailed,
    required this.localOnly,
    this.hasGoogle = false,
  });

  final List<DeviceCalendarInfo> calendars;
  final PhoneExportTarget initial;
  final bool createFailed;

  /// A new calendar would live only on this phone (Android).
  final bool localOnly;

  /// The phone has a Google account: a new calendar would not show in
  /// Google Calendar, and the picker says so.
  final bool hasGoogle;

  @override
  State<PhoneExportPicker> createState() => _PhoneExportPickerState();
}

class _PhoneExportPickerState extends State<PhoneExportPicker> {
  late PhoneExportTarget _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool canCreate = !widget.createFailed;
    return Column(
      key: const Key('phoneExportPicker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.createFailed)
          Text(
            l10n.phoneExportCreateFailed,
            key: const Key('phoneExportCreateFailed'),
            style: context.textStyles.caption,
          ),
        PhoneExportPickerOptions(
          groups: groupPhoneCalendars(l10n, widget.calendars),
          selected: _selected,
          offerNew: canCreate,
          localOnly: widget.localOnly,
          hasGoogle: widget.hasGoogle,
          onSelect: (PhoneExportTarget t) => setState(() => _selected = t),
        ),
        const SizedBox(height: AppSpacing.space4),
        AppButton(
          key: const Key('phoneExportUse'),
          label: l10n.phoneExportUseCalendar,
          size: AppButtonSize.large,
          onPressed: !canCreate && _selected is NewObojeCalendar
              ? null
              : () => Navigator.of(context).pop(_selected),
        ),
      ],
    );
  }
}
