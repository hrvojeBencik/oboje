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

/// The picker's first choice: the primary Google calendar when the phone
/// has a Google account (on iPhone and Android), so the events reach
/// Google Calendar on every device. A new "Oboje" calendar can never live
/// in a Google account (it lands in iCloud, or only on the phone), so it is
/// the first choice only without one. [current] (moving the export) wins.
PhoneExportTarget defaultPhoneExportTarget(
  List<DeviceCalendarInfo> calendars, {
  required TargetPlatform platform,
  String? current,
}) {
  if (current != null &&
      calendars.any((DeviceCalendarInfo c) => c.id == current)) {
    return ExistingCalendar(current);
  }
  final DeviceCalendarInfo? google = googleExportCalendar(calendars);
  if (google != null) return ExistingCalendar(google.id);
  return const NewObojeCalendar();
}
