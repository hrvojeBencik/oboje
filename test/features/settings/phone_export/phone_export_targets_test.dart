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
// How iOS lists a Google account: CalDAV, named "Gmail"; the primary
// calendar carries the address.
const DeviceCalendarInfo _iosGoogle = DeviceCalendarInfo(
  id: 'ig',
  name: 'me@gmail.com',
  accountType: 'caldav',
  accountName: 'Gmail',
);
const DeviceCalendarInfo _iosGoogleOther = DeviceCalendarInfo(
  id: 'ig2',
  name: 'Family',
  accountType: 'caldav',
  accountName: 'Gmail',
);
const DeviceCalendarInfo _googleReadOnly = DeviceCalendarInfo(
  id: 'gr',
  name: 'Holidays',
  accountType: 'com.google',
  accountName: 'me@gmail.com',
  readOnly: true,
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

    test('iPhone: the Google calendar when there is one (a new calendar '
        'would land in iCloud, out of Google Calendar), else a new one', () {
      final PhoneExportTarget google = pick(const [
        _icloud,
        _iosGoogleOther,
        _iosGoogle,
      ], TargetPlatform.iOS);
      expect((google as ExistingCalendar).calendarId, 'ig');
      expect(
        pick(const [_icloud], TargetPlatform.iOS),
        isA<NewObojeCalendar>(),
      );
    });

    test('a read-only Google calendar is never the first choice', () {
      expect(
        pick(const [_googleReadOnly, _icloud], TargetPlatform.iOS),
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
        pick(const [_icloud], TargetPlatform.iOS, current: 'gone'),
        isA<NewObojeCalendar>(),
      );
    });
  });
}
