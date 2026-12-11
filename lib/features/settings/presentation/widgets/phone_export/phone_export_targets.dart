import 'package:flutter/foundation.dart';

import '../../../../../core/l10n/app_localizations.dart';
import '../../../../calendar/domain/device_calendar_source.dart';
import '../../../../calendar/domain/phone_sync/phone_export_status.dart';

/// The phone's writable calendars, one group per account (the account's
/// name as the heading), iCloud and Google first.
class PhoneCalendarGroup {
  const PhoneCalendarGroup(this.heading, this.calendars);
  final String heading;
  final List<DeviceCalendarInfo> calendars;
}

const List<DeviceCalendarAccount> _order = <DeviceCalendarAccount>[
  DeviceCalendarAccount.icloud,
  DeviceCalendarAccount.google,
  DeviceCalendarAccount.exchange,
  DeviceCalendarAccount.local,
  DeviceCalendarAccount.other,
];

String _heading(AppLocalizations l10n, DeviceCalendarInfo c) {
  final String? name = c.accountName;
  return switch (c.account) {
    DeviceCalendarAccount.local => l10n.phoneExportAccountLocal,
    _ when name != null && name.isNotEmpty => name,
    DeviceCalendarAccount.icloud => 'iCloud',
    DeviceCalendarAccount.google => 'Google',
    DeviceCalendarAccount.exchange => 'Exchange',
    DeviceCalendarAccount.other => l10n.phoneExportAccountOther,
  };
}

List<PhoneCalendarGroup> groupPhoneCalendars(
  AppLocalizations l10n,
  List<DeviceCalendarInfo> calendars,
) {
  final Map<String, List<DeviceCalendarInfo>> byHeading =
      <String, List<DeviceCalendarInfo>>{};
  final List<DeviceCalendarInfo> sorted = <DeviceCalendarInfo>[...calendars]
    ..sort(
      (DeviceCalendarInfo a, DeviceCalendarInfo b) =>
          _order.indexOf(a.account).compareTo(_order.indexOf(b.account)),
    );
  for (final DeviceCalendarInfo c in sorted) {
    byHeading
        .putIfAbsent(_heading(l10n, c), () => <DeviceCalendarInfo>[])
        .add(c);
  }
  return <PhoneCalendarGroup>[
    for (final MapEntry<String, List<DeviceCalendarInfo>> e
        in byHeading.entries)
      PhoneCalendarGroup(e.key, e.value),
  ];
}

/// The picker's first choice. iOS: a new "Oboje" calendar (in iCloud when
/// there is one). Android: the primary Google calendar, so the events
/// reach the user's other devices; a new calendar there lives only on the
/// phone. [current] (moving the export) wins.
PhoneExportTarget defaultPhoneExportTarget(
  List<DeviceCalendarInfo> calendars, {
  required TargetPlatform platform,
  String? current,
}) {
  if (current != null &&
      calendars.any((DeviceCalendarInfo c) => c.id == current)) {
    return ExistingCalendar(current);
  }
  if (platform == TargetPlatform.android) {
    for (final DeviceCalendarInfo c in calendars) {
      if (c.isPrimary && c.account == DeviceCalendarAccount.google) {
        return ExistingCalendar(c.id);
      }
    }
  }
  return const NewObojeCalendar();
}
