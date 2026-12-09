import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/reminder_option.dart';
import 'package:oboje_app/features/calendar/domain/usecases/add_event_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/delete_event_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/update_event_use_case.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/add_event_cubit.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/add_event_state.dart';

class _MockAddEvent extends Mock implements AddEventUseCase {}

class _MockUpdateEvent extends Mock implements UpdateEventUseCase {}

class _MockDeleteEvent extends Mock implements DeleteEventUseCase {}

final DateTime _now = DateTime(2026, 3, 15, 9);

Event _existingEvent() => Event(
  id: 'e1',
  title: 'Dinner',
  startsAt: DateTime(2026, 3, 20, 19, 30),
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
  late _MockDeleteEvent deleteEvent;

  AddEventCubit buildCubit({Event? editing, DateTime? initialDay}) =>
      AddEventCubit(
        editing,
        initialDay,
        addEvent,
        updateEvent,
        deleteEvent,
        FixedClock(_now),
      );

  setUp(() {
    addEvent = _MockAddEvent();
    updateEvent = _MockUpdateEvent();
    deleteEvent = _MockDeleteEvent();
  });

  group('audience', () {
    test('a new event is for both of us by default', () {
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      expect((cubit.state as AddEventEditing).isPersonal, isFalse);
    });

    test('Just me is sent to AddEventUseCase', () async {
      when(
        () => addEvent(
          title: 'Run',
          startsAt: any(named: 'startsAt'),
          endsAt: any(named: 'endsAt'),
          isPersonal: true,
        ),
      ).thenAnswer((_) async => _existingEvent());
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.isDirty, isFalse);
      cubit.titleChanged('Run');
      cubit.selectPersonal(true);
      expect((cubit.state as AddEventEditing).isPersonal, isTrue);
      await cubit.submit();
      verify(
        () => addEvent(
          title: 'Run',
          startsAt: any(named: 'startsAt'),
          endsAt: any(named: 'endsAt'),
          isPersonal: true,
        ),
      ).called(1);
    });

    test('editing starts from the event and submits the choice', () async {
      when(
        () => updateEvent(
          'e1',
          title: any(named: 'title'),
          startsAt: any(named: 'startsAt'),
          allDay: any(named: 'allDay'),
          location: any(named: 'location'),
          clearLocation: any(named: 'clearLocation'),
          reminderMinutes: any(named: 'reminderMinutes'),
          clearReminderMinutes: any(named: 'clearReminderMinutes'),
          isPinned: any(named: 'isPinned'),
          isPersonal: false,
          clearEndsAt: any(named: 'clearEndsAt'),
          repeatRule: any(named: 'repeatRule'),
          clearRepeatUntil: any(named: 'clearRepeatUntil'),
        ),
      ).thenAnswer((_) async {});
      final AddEventCubit cubit = buildCubit(
        editing: _existingEvent().copyWith(isPersonal: true),
      );
      addTearDown(cubit.close);
      expect((cubit.state as AddEventEditing).isPersonal, isTrue);
      cubit.selectPersonal(false);
      await cubit.submit();
      expect((cubit.state as AddEventSaved).event.isPersonal, isFalse);
    });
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
      'toggleAllDay(false) restores the time slot from before',
      build: buildCubit,
      act: (cubit) {
        cubit.selectDate(DateTime(2026, 4, 1));
        cubit.selectTime(14, 30);
        cubit.toggleAllDay(true);
        cubit.toggleAllDay(false);
      },
      verify: (cubit) {
        final state = cubit.state as AddEventEditing;
        expect(state.startsAt, DateTime(2026, 4, 1, 14, 30));
        expect(state.endsAt, DateTime(2026, 4, 1, 15, 30));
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
            endsAt: any(named: 'endsAt'),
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
            endsAt: any(named: 'endsAt'),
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
            isPersonal: false,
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
            isPersonal: false,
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
            isPersonal: false,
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
            isPersonal: false,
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

  group('defaults', () {
    test('a new event starts the next full hour, one hour long', () {
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      final AddEventEditing s = cubit.state as AddEventEditing;
      expect(
        s.startsAt,
        DateTime(_now.year, _now.month, _now.day, _now.hour + 1),
      );
      expect(s.endsAt!.difference(s.startsAt), const Duration(hours: 1));
      expect(s.allDay, isFalse);
      expect(s.repeatRule, RepeatRule.never);
    });

    test('the selected calendar day is used, at the next full hour', () {
      final AddEventCubit cubit = buildCubit(initialDay: DateTime(2026, 5, 2));
      addTearDown(cubit.close);
      final AddEventEditing s = cubit.state as AddEventEditing;
      expect(s.startsAt, DateTime(2026, 5, 2, _now.hour + 1));
      expect(s.endsAt, DateTime(2026, 5, 2, _now.hour + 2));
    });

    test(
      'between 23:00 and 23:59 without initialDay stays on today (23:00), '
      'does not roll over to tomorrow 00:00',
      () {
        final AddEventCubit cubit = AddEventCubit(
          null,
          null,
          addEvent,
          updateEvent,
          deleteEvent,
          FixedClock(DateTime(2026, 3, 15, 23, 15)),
        );
        addTearDown(cubit.close);
        final AddEventEditing s = cubit.state as AddEventEditing;
        expect(s.startsAt, DateTime(2026, 3, 15, 23, 0));
      },
    );

    test(
      'late evening (22:30): toggling all-day on a picked date keeps a '
      'single-day event instead of spilling into the next day',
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
            isPersonal: any(named: 'isPersonal'),
          ),
        ).thenAnswer((_) async => _existingEvent());
        final AddEventCubit cubit = AddEventCubit(
          null,
          DateTime(2026, 5, 2),
          addEvent,
          updateEvent,
          deleteEvent,
          FixedClock(DateTime(2026, 3, 15, 22, 30)),
        );
        addTearDown(cubit.close);
        cubit.titleChanged('Holiday');
        cubit.toggleAllDay(true);
        final AddEventEditing s = cubit.state as AddEventEditing;
        expect(s.startsAt, DateTime(2026, 5, 2));
        expect(s.endsAt, DateTime(2026, 5, 2));
        await cubit.submit();
        verify(
          () => addEvent(
            title: 'Holiday',
            startsAt: DateTime(2026, 5, 2),
            endsAt: null,
            allDay: true,
            location: null,
            repeatRule: RepeatRule.never,
            repeatUntil: null,
            reminderMinutes: null,
            isPinned: false,
            isPersonal: false,
          ),
        ).called(1);
      },
    );

    test(
      'editing a UTC event near midnight uses its local calendar day and clock',
      () {
        final DateTime localStart = DateTime(2026, 3, 21, 0, 30);
        final DateTime localEnd = DateTime(2026, 3, 21, 1, 30);
        final Event utcEvent = Event(
          id: 'e-utc',
          title: 'Late flight',
          startsAt: localStart.toUtc(),
          endsAt: localEnd.toUtc(),
          createdBy: 'u1',
          updatedAt: _now,
        );
        final AddEventCubit cubit = buildCubit(editing: utcEvent);
        addTearDown(cubit.close);
        final AddEventEditing s = cubit.state as AddEventEditing;
        expect(s.startsAt.isUtc, isFalse);
        expect(s.startsAt, localStart);
        expect(s.endsAt, localEnd);

        cubit.selectTime(10, 0);
        final AddEventEditing afterTime = cubit.state as AddEventEditing;
        expect(afterTime.startsAt, DateTime(2026, 3, 21, 10, 0));
        expect(afterTime.endsAt, DateTime(2026, 3, 21, 11, 0));
      },
    );
  });

  group('end and repeat', () {
    test('moving the start keeps the length', () {
      final AddEventCubit cubit = buildCubit(initialDay: DateTime(2026, 5, 2));
      addTearDown(cubit.close);
      cubit.selectDuration(const Duration(hours: 2));
      cubit.selectTime(16, 15);
      final AddEventEditing s = cubit.state as AddEventEditing;
      expect(s.startsAt, DateTime(2026, 5, 2, 16, 15));
      expect(s.endsAt, DateTime(2026, 5, 2, 18, 15));
      cubit.selectDate(DateTime(2026, 5, 9));
      expect(
        (cubit.state as AddEventEditing).endsAt,
        DateTime(2026, 5, 9, 18, 15),
      );
    });

    test('quick picks set the duration; evening ends at 23:00', () {
      final AddEventCubit cubit = buildCubit(initialDay: DateTime(2026, 5, 2));
      addTearDown(cubit.close);
      cubit.selectTime(19, 0);
      cubit.selectDuration(const Duration(minutes: 30));
      expect(
        (cubit.state as AddEventEditing).endsAt,
        DateTime(2026, 5, 2, 19, 30),
      );
      cubit.selectEndOfEvening();
      expect((cubit.state as AddEventEditing).endsAt, DateTime(2026, 5, 2, 23));
      cubit.clearEnd();
      expect((cubit.state as AddEventEditing).endsAt, isNull);
    });

    test('an end time before the start rolls over to the next day', () {
      final AddEventCubit cubit = buildCubit(initialDay: DateTime(2026, 5, 2));
      addTearDown(cubit.close);
      cubit.selectTime(22, 0);
      cubit.selectEndTime(1, 0);
      final AddEventEditing s = cubit.state as AddEventEditing;
      expect(s.endsAt, DateTime(2026, 5, 3, 1));
      expect(s.endInvalid, isFalse);
    });

    test('an end before the start day is invalid and blocks submit', () async {
      final AddEventCubit cubit = buildCubit();
      addTearDown(cubit.close);
      cubit.titleChanged('X');
      final DateTime start = (cubit.state as AddEventEditing).startsAt;
      cubit.selectEndDate(start.subtract(const Duration(days: 1)));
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

    test('delete calls the use case for the edited event', () async {
      when(() => deleteEvent('e1')).thenAnswer((_) async {});
      final AddEventCubit cubit = buildCubit(editing: _existingEvent());
      addTearDown(cubit.close);
      expect(await cubit.delete(), isTrue);
      verify(() => deleteEvent('e1')).called(1);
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

  group('isDirty', () {
    test('is false on open and true once a field changes', () {
      final AddEventCubit cubit = buildCubit();
      expect(cubit.isDirty, isFalse);
      cubit.titleChanged('Dinner');
      expect(cubit.isDirty, isTrue);
      cubit.titleChanged('');
      expect(cubit.isDirty, isFalse);
      cubit.locationChanged('Zagreb');
      expect(cubit.isDirty, isTrue);
    });
  });
}
