import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/data/device_calendar_prefs_store.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_link_store.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/device_events.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';
import 'package:oboje_app/features/calendar/domain/usecases/delete_event_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/set_pinned_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_all_events_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_past_events_use_case.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/calendar_cubit.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/calendar_state.dart';
import 'package:oboje_app/features/calendar/presentation/selected_calendar_day.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/device_calendar_cubit.dart';

class _MockWatchAll extends Mock implements WatchAllEventsUseCase {}

class _MockWatchPast extends Mock implements WatchPastEventsUseCase {}

class _MockDelete extends Mock implements DeleteEventUseCase {}

class _MockPin extends Mock implements SetPinnedUseCase {}

final DateTime _now = DateTime(2026, 3, 15, 9);

DeviceEvent _device(
  String id,
  DateTime start,
  DateTime end, {
  bool allDay = false,
  String calendar = 'work',
}) => DeviceEvent(
  id: id,
  calendarId: calendar,
  calendarName: 'Work',
  title: 'Phone $id',
  start: start,
  end: end,
  allDay: allDay,
  colorValue: 0xFF3366CC,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeDeviceCalendarSource source;
  late FakeDeviceCalendarPrefsStore store;
  late DeviceCalendarCubit device;
  late StreamController<List<Event>> upcoming;
  late _MockWatchAll watchAll;
  late CalendarCubit cubit;
  late AppDatabase db;
  late PhoneCalendarLinkStore links;
  late CurrentPartnership current;

  Future<CalendarLoaded> settle() async {
    // Let the stream and the device reads finish.
    for (int i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return cubit.state as CalendarLoaded;
  }

  setUp(() {
    db = AppDatabase.forTesting();
    links = PhoneCalendarLinkStore(db);
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    source = FakeDeviceCalendarSource()
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const [
        DeviceCalendarInfo(id: 'work', name: 'Work'),
        DeviceCalendarInfo(id: 'other', name: 'Other'),
      ]
      ..phoneEvents = [
        _device('today', DateTime(2026, 3, 15, 18), DateTime(2026, 3, 15, 19)),
        _device('soon', DateTime(2026, 3, 17, 10), DateTime(2026, 3, 17, 11)),
        _device(
          'holiday',
          DateTime(2026, 3, 20),
          DateTime(2026, 3, 21),
          allDay: true,
        ),
        _device(
          'hidden',
          DateTime(2026, 3, 17, 12),
          DateTime(2026, 3, 17, 13),
          calendar: 'other',
        ),
        _device('april', DateTime(2026, 4, 2, 9), DateTime(2026, 4, 2, 10)),
      ];
    store = FakeDeviceCalendarPrefsStore()
      ..saved = const DeviceCalendarPrefs(enabled: true, selectedIds: {'work'});
    device = DeviceCalendarCubit(source, store);
    upcoming = StreamController<List<Event>>.broadcast();
    watchAll = _MockWatchAll();
    when(() => watchAll()).thenAnswer((_) => upcoming.stream);
    cubit = CalendarCubit(
      watchAll,
      _MockWatchPast(),
      _MockDelete(),
      _MockPin(),
      FixedClock(_now),
      device,
      source,
      SelectedCalendarDayStore(),
      links,
      current,
    );
  });

  tearDown(() async {
    await cubit.close();
    await device.close();
    await upcoming.close();
    await db.close();
  });

  Event shared(String id, DateTime at) => Event(
    id: id,
    title: 'Shared $id',
    startsAt: at,
    createdBy: 'u1',
    updatedAt: _now,
  );

  test('merges selected phone events into the agenda, soonest first', () async {
    cubit.start();
    upcoming.add([shared('s1', DateTime(2026, 3, 16, 12))]);
    final CalendarLoaded state = await settle();

    final List<String> ids = [
      for (final g in state.groups) ...[for (final e in g.events) e.id],
    ];
    expect(ids, [
      'device:today',
      's1',
      'device:soon',
      'device:holiday',
      'device:april',
    ]);
    expect(
      ids.contains('device:hidden'),
      isFalse,
      reason: 'calendar not selected',
    );
    expect(state.deviceById['device:soon']!.calendarName, 'Work');
    expect(state.pinnedIds, isEmpty);
  });

  test('phone events show on the strip data and the selected day', () async {
    cubit.start();
    upcoming.add([shared('s1', DateTime(2026, 3, 17, 8))]);
    await settle();
    cubit.selectDay(DateTime(2026, 3, 17));
    final CalendarLoaded state = await settle();

    expect(state.deviceEvents.map((e) => e.id), contains('soon'));
    expect(state.dayEvents.map((e) => e.id), ['s1', 'device:soon']);
  });

  test('reads only the visible range, then more as the strip pages', () async {
    cubit.start();
    upcoming.add(const []);
    await settle();

    // Agenda window (today + 90 days) and the selected month +/- 1.
    final DateTime lastRead = source.eventRanges
        .map((r) => r.$2)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    expect(lastRead.isAfter(DateTime(2026, 6, 13)), isTrue);
    expect(source.eventRanges.every((r) => r.$1.day == 1), isTrue);
    final int before = source.eventsCalls;

    // Paging back to a month already read costs nothing.
    cubit.showDeviceEventsAround(DateTime(2026, 4, 5));
    await settle();
    expect(source.eventsCalls, before);

    // A month far away is read on demand.
    cubit.showDeviceEventsAround(DateTime(2027, 1, 5));
    await settle();
    expect(source.eventsCalls, greaterThan(before));
    expect(source.eventRanges.any((r) => r.$1 == DateTime(2027, 1)), isTrue);
  });

  test(
    'turning the feature off removes phone events without a restart',
    () async {
      cubit.start();
      upcoming.add(const []);
      expect((await settle()).deviceEvents, isNotEmpty);

      await device.setEnabled(false);
      final CalendarLoaded state = await settle();

      expect(state.deviceEvents, isEmpty);
      expect(state.groups, isEmpty);
    },
  );

  test('changing the selection re-reads the phone', () async {
    cubit.start();
    upcoming.add(const []);
    await settle();

    await device.toggleCalendar('other');
    final CalendarLoaded state = await settle();

    expect(state.deviceEvents.map((e) => e.id), contains('hidden'));
  });

  test('nothing is read while the feature is off or not permitted', () async {
    store.saved = const DeviceCalendarPrefs();
    cubit.start();
    upcoming.add(const []);
    final CalendarLoaded state = await settle();

    expect(state.deviceEvents, isEmpty);
    expect(source.eventsCalls, 0);
    expect(source.requestCalls, 0);
  });

  test('phone events never reach the events repository path: the agenda only '
      'asks the repository stream, and stand-ins are marked', () async {
    cubit.start();
    upcoming.add(const []);
    final CalendarLoaded state = await settle();

    verify(() => watchAll()).called(1);
    for (final g in state.groups) {
      for (final e in g.events) {
        expect(isDeviceEventId(e.id), isTrue);
        expect(e.createdBy, deviceEventAuthor);
        expect(e.isPinned, isFalse);
        expect(e.reminderMinutes, isNull);
      }
    }
  });

  group('Oboje events added to the phone calendar', () {
    test(
      'a copy carrying the Oboje link or marker is never shown twice',
      () async {
        source.phoneEvents = [
          ...source.phoneEvents,
          DeviceEvent(
            id: 'copy-url',
            calendarId: 'work',
            calendarName: 'Work',
            title: 'Shared s1',
            start: DateTime(2026, 3, 16, 12),
            end: DateTime(2026, 3, 16, 13),
            url: 'oboje://calendar?event=s1',
          ),
          DeviceEvent(
            id: 'copy-marker',
            calendarId: 'work',
            calendarName: 'Work',
            title: 'Moved copy',
            start: DateTime(2026, 3, 16, 14),
            end: DateTime(2026, 3, 16, 15),
            description: 'Bring wine\nOboje · oboje://calendar?event=s2',
          ),
        ];
        cubit.start();
        upcoming.add([shared('s1', DateTime(2026, 3, 16, 12))]);
        final CalendarLoaded state = await settle();

        final List<String> ids = [
          for (final g in state.groups) ...[for (final e in g.events) e.id],
        ];
        expect(ids, isNot(contains('device:copy-url')));
        expect(ids, isNot(contains('device:copy-marker')));
        expect(ids, contains('s1'));
        expect(ids, contains('device:today'));
      },
    );

    test('a linked copy that lost its link and marker is not shown twice '
        '(Google drops the url; the user cleared the notes)', () async {
      source.phoneEvents = [
        ...source.phoneEvents,
        DeviceEvent(
          id: 'series-1@1',
          eventId: 'series-1',
          calendarId: 'work',
          calendarName: 'Work',
          title: 'Gym',
          start: DateTime(2026, 3, 16, 7),
          end: DateTime(2026, 3, 16, 8),
          isRecurring: true,
        ),
      ];
      await links.save(
        PhoneLink(
          eventId: 's1',
          partnershipId: 'p1',
          calendarId: 'work',
          deviceEventId: 'series-1',
          obojeFp: '',
          deviceFp: '',
          syncedAt: _now,
        ),
      );
      cubit.start();
      upcoming.add([shared('s1', DateTime(2026, 3, 16, 7))]);
      final CalendarLoaded state = await settle();

      final List<String> ids = [
        for (final g in state.groups) ...[for (final e in g.events) e.id],
      ];
      expect(ids, isNot(contains('device:series-1@1')));
      expect(ids, contains('s1'));
      expect(ids, contains('device:today'));
    });

    test('the calendar Oboje created for them is not read', () async {
      store.saved = const DeviceCalendarPrefs(
        enabled: true,
        selectedIds: {'work'},
        exportEnabled: true,
        exportCalendarId: 'work',
        exportCalendarCreatedByApp: true,
      );
      cubit.start();
      upcoming.add([shared('s1', DateTime(2026, 3, 16, 12))]);
      final CalendarLoaded state = await settle();

      final List<String> ids = [
        for (final g in state.groups) ...[for (final e in g.events) e.id],
      ];
      expect(ids, ['s1']);
      expect(device.state.visibleCalendars.map((c) => c.id), ['other']);
    });

    test(
      'a calendar of the user\'s own that receives them stays readable',
      () async {
        store.saved = const DeviceCalendarPrefs(
          enabled: true,
          selectedIds: {'work'},
          exportEnabled: true,
          exportCalendarId: 'work',
        );
        cubit.start();
        upcoming.add([shared('s1', DateTime(2026, 3, 16, 12))]);
        final CalendarLoaded state = await settle();

        final List<String> ids = [
          for (final g in state.groups) ...[for (final e in g.events) e.id],
        ];
        expect(ids, contains('device:today'));
      },
    );
  });
}
