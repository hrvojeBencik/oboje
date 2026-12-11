import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations_en.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_export_status.dart';
import 'package:oboje_app/features/settings/presentation/widgets/phone_export/phone_export_targets.dart';

const DeviceCalendarInfo _google = DeviceCalendarInfo(
  id: 'g',
  name: 'Personal',
  accountType: 'com.google',
  accountName: 'me@gmail.com',
  isPrimary: true,
);
const DeviceCalendarInfo _googleWork = DeviceCalendarInfo(
  id: 'g2',
  name: 'Work',
  accountType: 'com.google',
  accountName: 'me@gmail.com',
);
const DeviceCalendarInfo _icloud = DeviceCalendarInfo(
  id: 'i',
  name: 'Home',
  accountType: 'caldav',
  accountName: 'iCloud',
);
const DeviceCalendarInfo _local = DeviceCalendarInfo(
  id: 'l',
  name: 'Calendar',
  accountType: 'local',
);

void main() {
  test('groups calendars by account, iCloud first, local by name', () {
    final List<PhoneCalendarGroup> groups = groupPhoneCalendars(
      AppLocalizationsEn(),
      const <DeviceCalendarInfo>[_local, _google, _icloud, _googleWork],
    );
    expect(groups.map((g) => g.heading), [
      'iCloud',
      'me@gmail.com',
      'On this phone',
    ]);
    expect(groups[1].calendars.map((c) => c.id), ['g', 'g2']);
  });

  group('the first choice', () {
    PhoneExportTarget pick(
      List<DeviceCalendarInfo> calendars,
      TargetPlatform platform, {
      String? current,
    }) => defaultPhoneExportTarget(
      calendars,
      platform: platform,
      current: current,
    );

    test('iPhone: a new Oboje calendar', () {
      expect(
        pick(const [_google, _icloud], TargetPlatform.iOS),
        isA<NewObojeCalendar>(),
      );
    });

    test('Android: the primary Google calendar, else a new one', () {
      final PhoneExportTarget google = pick(const [
        _googleWork,
        _google,
      ], TargetPlatform.android);
      expect((google as ExistingCalendar).calendarId, 'g');
      expect(
        pick(const [_local], TargetPlatform.android),
        isA<NewObojeCalendar>(),
      );
    });

    test('moving: the current calendar while it exists', () {
      final PhoneExportTarget current = pick(
        const [_google, _icloud],
        TargetPlatform.iOS,
        current: 'i',
      );
      expect((current as ExistingCalendar).calendarId, 'i');
      expect(
        pick(const [_google], TargetPlatform.iOS, current: 'gone'),
        isA<NewObojeCalendar>(),
      );
    });
  });
}
