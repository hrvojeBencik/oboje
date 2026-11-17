import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/date_only.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/device_events.dart';

/// Opens the small read-only sheet for an event from the phone's calendar:
/// title, when, which calendar, and "Open in Calendar". There is nothing to
/// edit or delete; the event belongs to the phone's Calendar app.
Future<void> showDeviceEventSheet(BuildContext context, DeviceEvent event) {
  return AppBottomSheet.show<void>(
    context,
    child: DeviceEventSheet(event: event),
  );
}

class DeviceEventSheet extends StatelessWidget {
  const DeviceEventSheet({super.key, required this.event});

  final DeviceEvent event;

  /// "Fri 2 Oct · 10:00 – 11:30", or for all-day / several days
  /// "Fri 2 Oct · All day", "Fri 2 Oct – Sun 4 Oct".
  String _when(BuildContext context, AppLocalizations l10n) {
    final String locale = Localizations.localeOf(context).toString();
    final DateFormat day = DateFormat('EEE d MMM', locale);
    final DateFormat time = DateFormat('HH:mm', locale);
    final DateTime start = event.start;
    final DateTime lastDay = deviceEventLastDay(event);
    final bool multiDay = lastDay.isAfter(dateOnly(start));
    if (event.allDay) {
      return multiDay
          ? '${day.format(start)} – ${day.format(lastDay)}'
          : '${day.format(start)} · ${l10n.allDay}';
    }
    if (!event.end.isAfter(start)) {
      return '${day.format(start)} · ${time.format(start)}';
    }
    if (multiDay) {
      return '${day.format(start)} ${time.format(start)} – '
          '${day.format(event.end)} ${time.format(event.end)}';
    }
    return '${day.format(start)} · ${time.format(start)} – '
        '${time.format(event.end)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final int? color = event.colorValue;
    final String? location = event.location;
    return Semantics(
      container: true,
      label: l10n.fromYourPhone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            event.title.isEmpty ? l10n.deviceEventNoTitle : event.title,
            key: const Key('deviceEventTitle'),
            style: context.textStyles.heading,
          ),
          const SizedBox(height: AppSpacing.space2),
          Text(
            _when(context, l10n),
            key: const Key('deviceEventWhen'),
            style: context.textStyles.body,
          ),
          if (location != null && location.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space1),
            Text(location, style: context.textStyles.caption),
          ],
          const SizedBox(height: AppSpacing.space4),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color == null ? c.textMuted : Color(color),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  event.calendarName,
                  key: const Key('deviceEventCalendar'),
                  style: context.textStyles.label,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space2),
          Row(
            children: [
              Icon(
                Icons.smartphone_outlined,
                size: AppSizing.iconSmall,
                color: c.textMuted,
              ),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  l10n.deviceEventReadOnlyNote,
                  style: context.textStyles.caption,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space5),
          AppButton(
            key: const Key('deviceEventOpen'),
            label: l10n.deviceEventOpen,
            variant: AppButtonVariant.secondary,
            onPressed: () =>
                unawaited(getIt<DeviceCalendarSource>().openEvent(event)),
          ),
        ],
      ),
    );
  }
}
