import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
          ),
        ).called(1);
      },
    );
  });
}
