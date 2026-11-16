import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/converters.dart' show RepeatRule;
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/reminder_option.dart';
import 'package:twogether_app/features/calendar/domain/usecases/add_event_use_case.dart';
import 'package:twogether_app/features/calendar/domain/usecases/update_event_use_case.dart';
import 'package:twogether_app/features/calendar/presentation/bloc/add_event_cubit.dart';
import 'package:twogether_app/features/calendar/presentation/bloc/add_event_state.dart';

class _MockAddEvent extends Mock implements AddEventUseCase {}

class _MockUpdateEvent extends Mock implements UpdateEventUseCase {}

final DateTime _now = DateTime.utc(2026, 3, 15, 9);

Event _existingEvent() => Event(
  id: 'e1',
  title: 'Dinner',
  startsAt: DateTime.utc(2026, 3, 20, 19, 30),
  location: 'Ambar',
  reminderMinutes: 60,
  isPinned: true,
  createdBy: 'u1',
  updatedAt: _now,
);

void main() {
  setUpAll(() {
    registerFallbackValue(_now);
    registerFallbackValue(RepeatRule.never);
  });

  late _MockAddEvent addEvent;
  late _MockUpdateEvent updateEvent;

  AddEventCubit buildCubit({Event? editing}) =>
      AddEventCubit(editing, addEvent, updateEvent, FixedClock(_now));

  setUp(() {
    addEvent = _MockAddEvent();
    updateEvent = _MockUpdateEvent();
  });

  group('creating', () {
    blocTest<AddEventCubit, AddEventState>(
      'starts with an empty title and no reminder/pin',
      build: buildCubit,
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.title, isEmpty);
        expect(state.reminder, ReminderOption.none);
        expect(state.isPinned, isFalse);
        expect(state.allDay, isFalse);
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'selectDate keeps the time of day; selectTime keeps the date',
      build: buildCubit,
      act: (cubit) {
        cubit.selectDate(DateTime(2026, 4, 1));
        cubit.selectTime(14, 30);
      },
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.startsAt, DateTime(2026, 4, 1, 14, 30));
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'toggleAllDay(true) normalises startsAt to local midnight',
      build: buildCubit,
      act: (cubit) {
        cubit.selectDate(DateTime(2026, 4, 1));
        cubit.selectTime(14, 30);
        cubit.toggleAllDay(true);
      },
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.startsAt, DateTime(2026, 4, 1));
        expect(state.allDay, isTrue);
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'toggleAllDay(false) leaves startsAt untouched',
      build: buildCubit,
      act: (cubit) {
        cubit.selectDate(DateTime(2026, 4, 1));
        cubit.selectTime(14, 30);
        cubit.toggleAllDay(true);
        cubit.toggleAllDay(false);
      },
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.startsAt, DateTime(2026, 4, 1));
        expect(state.allDay, isFalse);
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'submit does nothing when the title is blank',
      build: buildCubit,
      act: (cubit) => cubit.submit(),
      verify: (_) {
        verifyNever(
          () => addEvent(
            title: any(named: 'title'),
            startsAt: any(named: 'startsAt'),
            endsAt: any(named: 'endsAt'),
            allDay: any(named: 'allDay'),
            location: any(named: 'location'),
            category: any(named: 'category'),
            reminderMinutes: any(named: 'reminderMinutes'),
            isPinned: any(named: 'isPinned'),
          ),
        );
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'submit calls AddEventUseCase with the entered fields and emits saved',
      setUp: () {
        when(
          () => addEvent(
            title: 'Anniversary dinner',
            startsAt: any(named: 'startsAt'),
            allDay: false,
            location: 'Ambar',
            category: null,
            reminderMinutes: 1440,
            isPinned: true,
          ),
        ).thenAnswer((_) async => _existingEvent());
      },
      build: buildCubit,
      act: (cubit) {
        cubit.titleChanged('Anniversary dinner');
        cubit.locationChanged('Ambar');
        cubit.selectReminder(ReminderOption.d1);
        cubit.togglePinned(true);
        return cubit.submit();
      },
      verify: (cubit) {
        verify(
          () => addEvent(
            title: 'Anniversary dinner',
            startsAt: any(named: 'startsAt'),
            allDay: false,
            location: 'Ambar',
            category: null,
            reminderMinutes: 1440,
            isPinned: true,
          ),
        ).called(1);
        expect(cubit.state, AddEventState.saved(_existingEvent()));
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'submit normalises an all-day event to local midnight',
      setUp: () {
        when(
          () => addEvent(
            title: 'Beach day',
            startsAt: DateTime(2026, 4, 1),
            allDay: true,
            location: null,
            category: null,
            reminderMinutes: null,
            isPinned: false,
          ),
        ).thenAnswer((_) async => _existingEvent());
      },
      build: buildCubit,
      act: (cubit) {
        cubit.titleChanged('Beach day');
        cubit.selectDate(DateTime(2026, 4, 1));
        cubit.selectTime(14, 30);
        cubit.toggleAllDay(true);
        return cubit.submit();
      },
      verify: (_) {
        verify(
          () => addEvent(
            title: 'Beach day',
            startsAt: DateTime(2026, 4, 1),
            allDay: true,
            location: null,
            category: null,
            reminderMinutes: null,
            isPinned: false,
          ),
        ).called(1);
      },
    );
  });

  group('editing', () {
    blocTest<AddEventCubit, AddEventState>(
      'prefills every field from the existing event',
      build: () => buildCubit(editing: _existingEvent()),
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.title, 'Dinner');
        expect(state.location, 'Ambar');
        expect(state.reminder, ReminderOption.h1);
        expect(state.isPinned, isTrue);
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'submit calls UpdateEventUseCase for the event being edited',
      setUp: () {
        when(
          () => updateEvent(
            'e1',
            title: 'Dinner with Ana',
            startsAt: any(named: 'startsAt'),
            allDay: false,
            location: 'Ambar',
            clearLocation: false,
            reminderMinutes: 60,
            clearReminderMinutes: false,
            isPinned: true,
            clearEndsAt: true,
            repeatRule: RepeatRule.never,
            clearRepeatUntil: true,
          ),
        ).thenAnswer((_) async {});
      },
      build: () => buildCubit(editing: _existingEvent()),
      act: (cubit) {
        cubit.titleChanged('Dinner with Ana');
        return cubit.submit();
      },
      verify: (_) {
        verify(
          () => updateEvent(
            'e1',
            title: 'Dinner with Ana',
            startsAt: any(named: 'startsAt'),
            allDay: false,
            location: 'Ambar',
            clearLocation: false,
            reminderMinutes: 60,
            clearReminderMinutes: false,
            isPinned: true,
            clearEndsAt: true,
            repeatRule: RepeatRule.never,
            clearRepeatUntil: true,
          ),
        ).called(1);
      },
    );

    blocTest<AddEventCubit, AddEventState>(
      'submit on an all-day toggle normalises startsAt and clears endsAt',
      setUp: () {
        when(
          () => updateEvent(
            'e1',
            title: 'Dinner',
            startsAt: DateTime(2026, 3, 20),
            allDay: true,
            location: 'Ambar',
            clearLocation: false,
            reminderMinutes: 60,
            clearReminderMinutes: false,
            isPinned: true,
            clearEndsAt: true,
            repeatRule: RepeatRule.never,
            clearRepeatUntil: true,
          ),
        ).thenAnswer((_) async {});
      },
      build: () => buildCubit(editing: _existingEvent()),
      act: (cubit) {
        cubit.toggleAllDay(true);
        return cubit.submit();
      },
      verify: (cubit) {
        verify(
          () => updateEvent(
            'e1',
            title: 'Dinner',
            startsAt: DateTime(2026, 3, 20),
            allDay: true,
            location: 'Ambar',
            clearLocation: false,
            reminderMinutes: 60,
            clearReminderMinutes: false,
            isPinned: true,
            clearEndsAt: true,
            repeatRule: RepeatRule.never,
            clearRepeatUntil: true,
          ),
        ).called(1);
        final saved = cubit.state as AddEventSaved;
        expect(saved.event.startsAt, DateTime(2026, 3, 20));
        expect(saved.event.allDay, isTrue);
        expect(saved.event.endsAt, isNull);
      },
    );
  });

  group('end and repeat', () {
    test(
      'toggleEnd defaults to start + 1h; moving the start keeps the length',
      () {
        final AddEventCubit cubit = buildCubit();
        addTearDown(cubit.close);
        final DateTime start = (cubit.state as AddEventEditing).startsAt;
        cubit.toggleEnd(true);
        expect(
          (cubit.state as AddEventEditing).endsAt,
          start.add(const Duration(hours: 1)),
        );
        cubit.selectTime(start.hour == 23 ? 0 : start.hour + 1, 15);
        final AddEventEditing s = cubit.state as AddEventEditing;
        expect(s.endsAt!.difference(s.startsAt), const Duration(hours: 1));
        cubit.toggleEnd(false);
        expect((cubit.state as AddEventEditing).endsAt, isNull);
      },
    );

    test('an end not after the start is invalid and blocks submit', () async {
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.titleChanged('X');
      cubit.toggleEnd(true);
      final DateTime start = (cubit.state as AddEventEditing).startsAt;
      cubit.selectEndTime(start.hour, start.minute);
      expect((cubit.state as AddEventEditing).endInvalid, isTrue);
      await cubit.submit();
      expect(cubit.state, isA<AddEventEditing>());
      verifyNever(
        () => addEvent(
          title: any(named: 'title'),
          startsAt: any(named: 'startsAt'),
        ),
      );
    });

    test(
      'all-day end is date-only; same-day end is dropped on submit',
      () async {
        when(
          () => addEvent(
            title: any(named: 'title'),
            startsAt: any(named: 'startsAt'),
            endsAt: any(named: 'endsAt'),
            allDay: any(named: 'allDay'),
            location: any(named: 'location'),
            repeatRule: any(named: 'repeatRule'),
            repeatUntil: any(named: 'repeatUntil'),
            reminderMinutes: any(named: 'reminderMinutes'),
            isPinned: any(named: 'isPinned'),
          ),
        ).thenAnswer((i) async => _existingEvent());
        final AddEventCubit cubit = buildCubit();
        addTearDown(cubit.close);
        cubit.titleChanged('Trip');
        cubit.toggleAllDay(true);
        cubit.toggleEnd(true);
        final AddEventEditing s = cubit.state as AddEventEditing;
        expect(s.endsAt, s.startsAt);
        cubit.selectEndDate(s.startsAt.add(const Duration(days: 2)));
        final DateTime end = (cubit.state as AddEventEditing).endsAt!;
        expect([end.hour, end.minute], [0, 0]);
        await cubit.submit();
        verify(
          () => addEvent(
            title: 'Trip',
            startsAt: s.startsAt,
            endsAt: DateTime(end.year, end.month, end.day),
            allDay: true,
            location: null,
            repeatRule: RepeatRule.never,
            repeatUntil: null,
            reminderMinutes: null,
            isPinned: false,
          ),
        ).called(1);
      },
    );

    test('selecting never clears until; until before start is invalid', () {
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.selectRepeat(RepeatRule.monthly);
      cubit.toggleRepeatUntil(true);
      expect((cubit.state as AddEventEditing).repeatUntil, isNotNull);
      cubit.selectRepeatUntil(DateTime(2000));
      expect((cubit.state as AddEventEditing).untilInvalid, isTrue);
      cubit.selectRepeat(RepeatRule.never);
      expect((cubit.state as AddEventEditing).repeatUntil, isNull);
    });
  });
}
