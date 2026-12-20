import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/util/undo_snackbar.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/device_calendar_cubit.dart';
import 'package:oboje_app/features/calendar/domain/agenda_group.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/usecases/delete_event_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/set_pinned_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_past_events_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_all_events_use_case.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_link_store.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/calendar_cubit.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/calendar_state.dart';
import 'package:oboje_app/features/calendar/presentation/selected_calendar_day.dart';

class _MockWatchAll extends Mock implements WatchAllEventsUseCase {}

class _MockWatchPast extends Mock implements WatchPastEventsUseCase {}

class _MockDeleteEvent extends Mock implements DeleteEventUseCase {}

class _MockSetPinned extends Mock implements SetPinnedUseCase {}

final DateTime _now = DateTime.utc(2026, 3, 15, 9);

Event _event(
  String id, {
  DateTime? startsAt,
  bool isPinned = false,
  String title = 'Event',
}) => Event(
  id: id,
  title: title,
  startsAt: startsAt ?? _now,
  isPinned: isPinned,
  createdBy: 'u1',
  updatedAt: _now,
);

/// No exported copies.
class _NoLinks extends Fake implements PhoneCalendarLinkStore {
  @override
  Future<Set<String>> deviceEventIdsOf(String partnershipId) async =>
      const <String>{};
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(_now);
  });

  late _MockWatchAll watchAll;
  late _MockWatchPast watchPast;
  late _MockDeleteEvent deleteEvent;
  late _MockSetPinned setPinned;
  late FakeDeviceCalendarSource deviceSource;
  late StreamController<List<Event>> upcomingController;
  late StreamController<List<Event>> pastController;

  CalendarCubit buildCubit() => CalendarCubit(
    watchAll,
    watchPast,
    deleteEvent,
    setPinned,
    FixedClock(_now),
    DeviceCalendarCubit(deviceSource, FakeDeviceCalendarPrefsStore()),
    deviceSource,
    SelectedCalendarDayStore(),
    _NoLinks(),
    CurrentPartnership(),
  );

  setUp(() {
    watchAll = _MockWatchAll();
    watchPast = _MockWatchPast();
    deleteEvent = _MockDeleteEvent();
    setPinned = _MockSetPinned();
    deviceSource = FakeDeviceCalendarSource();
    upcomingController = StreamController<List<Event>>.broadcast();
    pastController = StreamController<List<Event>>.broadcast();
    when(() => watchAll()).thenAnswer((_) => upcomingController.stream);
    when(() => watchPast(any(), limit: any(named: 'limit')))
        .thenAnswer((_) => pastController.stream);
    when(() => deleteEvent(any())).thenAnswer((_) async {});
    when(() => setPinned(any(), any())).thenAnswer((_) async {});
    CalendarCubit.undoDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    CalendarCubit.undoDelay = kUndoDelay;
    await upcomingController.close();
    await pastController.close();
  });

  group('grouping', () {
    blocTest<CalendarCubit, CalendarState>(
      'buckets events into today/thisWeek/later sections',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        upcomingController.add([
          _event('today', startsAt: _now),
          _event('soon', startsAt: _now.add(const Duration(days: 3))),
          _event('far', startsAt: _now.add(const Duration(days: 30))),
        ]);
      },
      verify: (cubit) {
        final state = cubit.state as CalendarLoaded;
        expect(state.groups, hasLength(3));
        expect(state.groups[0].section, AgendaSection.today);
        expect(state.groups[1].section, AgendaSection.thisWeek);
        expect(state.groups[2].section, AgendaSection.later);
      },
    );

    blocTest<CalendarCubit, CalendarState>(
      'tracks pinned ids from the visible events',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        upcomingController.add([
          _event('pinned', isPinned: true),
          _event('plain'),
        ]);
      },
      verify: (cubit) {
        final state = cubit.state as CalendarLoaded;
        expect(state.pinnedIds, {'pinned'});
      },
    );

    blocTest<CalendarCubit, CalendarState>(
      'start emits error when the stream errors',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        upcomingController.addError(Exception('boom'));
      },
      expect: () => const [CalendarState.error()],
    );
  });

  group('delete with undo', () {
    blocTest<CalendarCubit, CalendarState>(
      'deleteEvent removes the event from view immediately, keeps it as '
      'pendingDelete, and commits the repository delete after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        upcomingController.add([_event('e1'), _event('e2')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteEvent('e1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (cubit) {
        // The repository delete is a fake here (unlike production, where
        // committing it changes the underlying stream, which is what
        // actually clears `pendingDelete` via a fresh emission) — so this
        // only checks the call itself, mirroring `ListsCubit`'s identical
        // test.
        verify(() => deleteEvent('e1')).called(1);
        final state = cubit.state as CalendarLoaded;
        expect(
          state.groups.expand((g) => g.events).map((e) => e.id),
          isNot(contains('e1')),
        );
      },
    );

    blocTest<CalendarCubit, CalendarState>(
      'undoDelete cancels the pending delete before undoDelay elapses',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        upcomingController.add([_event('e1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteEvent('e1');
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (_) {
        verifyNever(() => deleteEvent(any()));
      },
    );

    test(
      'close() flushes a still-pending delete instead of dropping it',
      () async {
        CalendarCubit.undoDelay = const Duration(seconds: 30);
        final cubit = buildCubit();
        cubit.start();
        upcomingController.add([_event('e1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteEvent('e1');

        await cubit.close();

        verify(() => deleteEvent('e1')).called(1);
      },
    );
  });

  group('earlier', () {
    blocTest<CalendarCubit, CalendarState>(
      'loadEarlier subscribes to watchPast and populates earlierEvents',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        upcomingController.add(const []);
        await Future<void>.delayed(Duration.zero);
        cubit.loadEarlier();
        pastController.add([
          _event('past1', startsAt: _now.subtract(const Duration(days: 1))),
        ]);
      },
      verify: (cubit) {
        verify(() => watchPast(any(), limit: CalendarCubit.earlierLimit))
            .called(1);
        final state = cubit.state as CalendarLoaded;
        expect(state.showEarlier, isTrue);
        expect(state.earlierEvents.map((e) => e.id), ['past1']);
      },
    );

    blocTest<CalendarCubit, CalendarState>(
      'active yearly event > 90 days away appears in upcoming Later and not under Earlier',
      build: buildCubit,
      act: (cubit) async {
        // _now is 2026-03-15; 90-day horizon ends mid-June.
        // Anniversary started July 2025 -> next occurrence is July 2026 (> 90d away).
        final Event anniversary = Event(
          id: 'anniv',
          title: 'Anniversary',
          startsAt: DateTime(2025, 7, 10),
          allDay: true,
          repeatRule: RepeatRule.yearly,
          createdBy: 'u1',
          updatedAt: _now,
        );
        final Event endedYearly = Event(
          id: 'ended-yearly',
          title: 'Old subscription',
          startsAt: DateTime(2024, 7, 10),
          allDay: true,
          repeatRule: RepeatRule.yearly,
          repeatUntil: DateTime(2025, 12, 31),
          createdBy: 'u1',
          updatedAt: _now,
        );
        cubit.start();
        upcomingController.add([anniversary, endedYearly]);
        await Future<void>.delayed(Duration.zero);
        cubit.loadEarlier();
        pastController.add([anniversary, endedYearly]);
      },
      verify: (cubit) {
        final state = cubit.state as CalendarLoaded;
        final List<Event> shown = state.groups.expand((g) => g.events).toList();
        expect(shown.map((e) => e.id), ['anniv']);
        expect(shown.single.startsAt, DateTime(2026, 7, 10));
        expect(state.earlierEvents.map((e) => e.id), ['ended-yearly']);
      },
    );
  });

  group('pin', () {
    blocTest<CalendarCubit, CalendarState>(
      'setPinned delegates to SetPinnedUseCase',
      build: buildCubit,
      act: (cubit) => cubit.setPinned('e1', true),
      verify: (_) {
        verify(() => setPinned('e1', true)).called(1);
      },
    );
  });

  group('repeating events and the day strip', () {
    final DateTime local = DateTime(_now.year, _now.month, _now.day, 9);

    Event weekly({String id = 'w'}) => Event(
      id: id,
      title: 'Gym',
      startsAt: DateTime(2026, 1, 5, 18),
      repeatRule: RepeatRule.weekly,
      createdBy: 'u1',
      updatedAt: _now,
    );

    blocTest<CalendarCubit, CalendarState>(
      'a repeating event shows its upcoming occurrences, one per week, and '
      'never past the horizon',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        upcomingController.add([weekly()]);
      },
      verify: (cubit) {
        final state = cubit.state as CalendarLoaded;
        final List<Event> shown = state.groups.expand((g) => g.events).toList();
        expect(shown.length, inInclusiveRange(12, 14));
        for (final Event e in shown) {
          expect(e.startsAt.weekday, DateTime.monday);
          expect(e.startsAt.hour, 18);
          expect(
            e.startsAt.isAfter(local.add(CalendarCubit.repeatHorizon)),
            isFalse,
          );
        }
        expect(state.events.single.id, 'w');
      },
    );

    test('selectDay filters the agenda to events covering that day, '
        'goToToday resets, setMonthView toggles', () async {
      final CalendarCubit cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.start();
      upcomingController.add([
        weekly(),
        Event(
          id: 'trip',
          title: 'Trip',
          startsAt: DateTime(2026, 3, 18),
          endsAt: DateTime(2026, 3, 20),
          allDay: true,
          createdBy: 'u2',
          updatedAt: _now,
        ),
      ]);
      await Future<void>.delayed(Duration.zero);
      cubit.selectDay(DateTime(2026, 3, 19, 13));
      cubit.setMonthView(true);

      CalendarLoaded state = cubit.state as CalendarLoaded;
      expect(state.dayFiltered, isTrue);
      expect(state.selectedDay, DateTime(2026, 3, 19));
      expect(state.monthView, isTrue);
      expect(state.dayEvents.map((e) => e.id), ['trip']);

      cubit.selectDay(DateTime(2026, 3, 16));
      state = cubit.state as CalendarLoaded;
      expect(state.dayEvents.map((e) => e.id), ['w']);

      cubit.goToToday();
      state = cubit.state as CalendarLoaded;
      expect(state.dayFiltered, isFalse);
      expect(state.dayEvents, isEmpty);
      expect(state.selectedDay, DateTime(_now.year, _now.month, _now.day));
    });

    test('selectDay updates SelectedCalendarDayStore; goToToday and close '
        'clear it', () async {
      final SelectedCalendarDayStore store = SelectedCalendarDayStore();
      final CalendarCubit cubit = CalendarCubit(
        watchAll,
        watchPast,
        deleteEvent,
        setPinned,
        FixedClock(_now),
        DeviceCalendarCubit(deviceSource, FakeDeviceCalendarPrefsStore()),
        deviceSource,
        store,
        _NoLinks(),
        CurrentPartnership(),
      );
      cubit.start();
      upcomingController.add(const <Event>[]);
      await Future<void>.delayed(Duration.zero);

      expect(store.day, isNull);
      cubit.selectDay(DateTime(2026, 3, 20, 15));
      expect(store.day, DateTime(2026, 3, 20));

      cubit.goToToday();
      expect(store.day, isNull);

      cubit.selectDay(DateTime(2026, 3, 25));
      expect(store.day, DateTime(2026, 3, 25));
      await cubit.close();
      expect(store.day, isNull);
    });
  });
}
