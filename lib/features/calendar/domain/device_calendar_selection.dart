import 'device_calendar_source.dart';

final RegExp _birthdayOrHoliday = RegExp(
  r'birthday|holiday|rođendan|praznic|blagdan|feiertag|anniversar',
  caseSensitive: false,
);

/// Which calendars to show the first time the feature is switched on:
/// the birthday and holiday calendars when the phone has any (the
/// low-noise ones), otherwise all of them.
Set<String> defaultDeviceCalendarSelection(List<DeviceCalendarInfo> all) {
  final Set<String> special = <String>{
    for (final DeviceCalendarInfo c in all)
      if (_birthdayOrHoliday.hasMatch(c.name) ||
          // Google's holiday and contacts calendars carry telling ids.
          c.id.contains('#holiday@') ||
          (c.accountName ?? '').contains('#holiday@') ||
          (c.accountName ?? '').contains('#contacts@'))
        c.id,
  };
  return special.isNotEmpty
      ? special
      : <String>{for (final DeviceCalendarInfo c in all) c.id};
}
