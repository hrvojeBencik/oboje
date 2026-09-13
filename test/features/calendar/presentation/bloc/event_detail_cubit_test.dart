import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/usecases/delete_event_use_case.dart';
import 'package:twogether_app/features/calendar/domain/usecases/set_pinned_use_case.dart';
import 'package:twogether_app/features/calendar/domain/usecases/watch_event_use_case.dart';
import 'package:twogether_app/features/calendar/presentation/bloc/event_detail_cubit.dart';
import 'package:twogether_app/features/calendar/presentation/bloc/event_detail_state.dart';

class _MockWatchEvent extends Mock implements WatchEventUseCase {}

class _MockSetPinned extends Mock implements SetPinnedUseCase {}

class _MockDeleteEvent extends Mock implements DeleteEventUseCase {}

final DateTime _now = DateTime.utc(2026, 3, 15, 9);

Event _event({bool isPinned = false}) => Event(
  id: 'e1',
  title: 'Anniversary dinner',
  startsAt: _now.add(const Duration(days: 12)),
  isPinned: isPinned,
  createdBy: 'u1',
  updatedAt: _now,
);

void main() {
  late _MockWatchEvent watchEvent;
  late _MockSetPinned setPinned;
  late _MockDeleteEvent deleteEvent;
  late StreamController<Event?> controller;

  EventDetailCubit buildCubit() => EventDetailCubit(
    'e1',
    watchEvent,
    setPinned,
    deleteEvent,
    FixedClock(_now),
  );

  setUp(() {
    watchEvent = _MockWatchEvent();
    setPinned = _MockSetPinned();
    deleteEvent = _MockDeleteEvent();
    controller = StreamController<Event?>.broadcast();
    when(() => watchEvent('e1')).thenAnswer((_) => controller.stream);
    when(() => setPinned(any(), any())).thenAnswer((_) async {});
    when(() => deleteEvent(any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await controller.close();
  });

  blocTest<EventDetailCubit, EventDetailState>(
    'start emits loaded once the stream delivers the event',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      controller.add(_event());
    },
    expect: () => [EventDetailState.loaded(_event(), now: _now)],
  );

  blocTest<EventDetailCubit, EventDetailState>(
    'emits missing once the event disappears',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      controller.add(_event());
      controller.add(null);
    },
    expect: () => [
      EventDetailState.loaded(_event(), now: _now),
      const EventDetailState.missing(),
    ],
  );

  blocTest<EventDetailCubit, EventDetailState>(
    'setPinned delegates to SetPinnedUseCase',
    build: buildCubit,
    act: (cubit) => cubit.setPinned(true),
    verify: (_) {
      verify(() => setPinned('e1', true)).called(1);
    },
  );

  blocTest<EventDetailCubit, EventDetailState>(
    'deleteEvent delegates to DeleteEventUseCase',
    build: buildCubit,
    act: (cubit) => cubit.deleteEvent(),
    verify: (_) {
      verify(() => deleteEvent('e1')).called(1);
    },
  );
}
