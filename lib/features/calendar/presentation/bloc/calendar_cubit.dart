import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/util/clock.dart';
import '../../domain/agenda_group.dart';
import '../../domain/entities/event.dart';
import '../../domain/event_occurrences.dart';
import '../../domain/usecases/delete_event_use_case.dart';
import '../../domain/usecases/set_pinned_use_case.dart';
import '../../domain/usecases/watch_past_events_use_case.dart';
import '../../domain/usecases/watch_all_events_use_case.dart';
import 'calendar_state.dart';

/// Drives `CalendarScreen`: the live events stream, expanded into
/// occurrences (`occurrencesInRange`) and bucketed by `groupEventsForAgenda`,
/// the week strip's selected day and week/month toggle, delete-with-undo (pattern from
/// `ListsCubit`, ../../../lists/presentation/bloc/lists_cubit.dart), pin
/// toggling and the lazily-loaded "Earlier" expander.
@injectable
class CalendarCubit extends Cubit<CalendarState> {
  CalendarCubit(
    this._watchAll,
    this._watchPast,
    this._deleteEvent,
    this._setPinned,
    this._clock,
  ) : super(const CalendarState.loading());

  final WatchAllEventsUseCase _watchAll;
  final WatchPastEventsUseCase _watchPast;
  final DeleteEventUseCase _deleteEvent;
  final SetPinnedUseCase _setPinned;
  final Clock _clock;

  /// Delay before a pending delete is actually sent to the repository.
  /// See `ListsCubit.undoDelay` for why this is mutable.
  static Duration undoDelay = const Duration(seconds: 8);

  /// Repeating events are expanded this far ahead in the upcoming agenda
  /// (one-off events always show, however far away).
  static const Duration repeatHorizon = Duration(days: 90);

  /// Most-recent past events to load per `loadEarlier` call.
  static const int earlierLimit = 20;

  StreamSubscription<List<Event>>? _upcomingSubscription;
  DateTime? _selectedDay;
  bool _dayFiltered = false;
  bool _monthView = false;
  StreamSubscription<List<Event>>? _earlierSubscription;
  Timer? _undoTimer;
  List<Event> _lastUpcoming = const <Event>[];
  List<Event> _earlierEvents = const <Event>[];
  bool _showEarlier = false;
  Event? _pendingDelete;

  /// Subscribes to the live upcoming-events stream. Safe to call again;
  /// the previous subscription is cancelled first.
  void start() {
    unawaited(_upcomingSubscription?.cancel());
    _upcomingSubscription = _watchAll().listen((List<Event> events) {
      _lastUpcoming = events;
      emit(_buildState());
    }, onError: (Object _, StackTrace _) => emit(const CalendarState.error()));
  }

  /// Subscribes to the last [earlierLimit] past events, expanding the
  /// "Earlier" section. A no-op once already expanded/subscribed.
  void loadEarlier() {
    if (_showEarlier) return;
    _showEarlier = true;
    emit(_buildState());
    unawaited(_earlierSubscription?.cancel());
    _earlierSubscription = _watchPast(_clock.now(), limit: earlierLimit).listen(
      (List<Event> events) {
        _earlierEvents = events;
        emit(_buildState());
      },
    );
  }

  /// Removes the event with [id] from view immediately and schedules its
  /// repository deletion after [undoDelay] unless [undoDelete] cancels it
  /// first, mirroring `ListsCubit.deleteList`.
  void deleteEvent(String id) {
    final Event? target = _find(id);
    if (target == null) return;
    unawaited(_flushPendingDelete());
    _pendingDelete = target;
    emit(_buildState());
    _undoTimer = Timer(undoDelay, () {
      _pendingDelete = null;
      unawaited(_deleteEvent(id));
    });
  }

  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    emit(_buildState());
  }

  /// Filters the agenda to [day] (any time of day) and marks it selected.
  void selectDay(DateTime day) {
    _selectedDay = dateOnly(day);
    _dayFiltered = true;
    if (state is CalendarLoaded) emit(_buildState());
  }

  /// Back to today with the full upcoming agenda.
  void goToToday() {
    _selectedDay = null;
    _dayFiltered = false;
    if (state is CalendarLoaded) emit(_buildState());
  }

  /// Expands the strip into the month grid, or collapses it to a week.
  void setMonthView(bool monthView) {
    _monthView = monthView;
    if (state is CalendarLoaded) emit(_buildState());
  }

  Future<void> setPinned(String id, bool isPinned) => _setPinned(id, isPinned);

  Event? _find(String id) {
    for (final Event event in _lastUpcoming) {
      if (event.id == id) return event;
    }
    return null;
  }

  CalendarState _buildState() {
    final Event? pending = _pendingDelete;
    final List<Event> visible = pending == null
        ? _lastUpcoming
        : [
            for (final Event event in _lastUpcoming)
              if (event.id != pending.id) event,
          ];
    final DateTime now = _clock.now();
    final DateTime today = dateOnly(now);
    final DateTime selected = _selectedDay ?? today;

    // Events still running, or starting this minute, are upcoming.
    final DateTime from = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    );
    final DateTime horizon = from.add(repeatHorizon);
    final DateTime farFuture = DateTime(now.year + 100);
    final List<Event> upcoming = <Event>[
      for (final Event event in visible)
        for (final EventOccurrence o in occurrencesInRange(
          event,
          from,
          event.repeatRule == RepeatRule.never ? farFuture : horizon,
        ))
          o.toEvent(),
    ]..sort((Event a, Event b) => a.startsAt.compareTo(b.startsAt));
    final Set<String> upcomingIds = {for (final Event e in upcoming) e.id};

    final List<Event> dayEvents = !_dayFiltered
        ? const <Event>[]
        : <Event>[
            for (final EventOccurrence o
                in occurrencesByDay(visible, selected, selected)[selected] ??
                    const <EventOccurrence>[])
              o.toEvent(),
          ];
    return CalendarState.loaded(
      groups: groupEventsForAgenda(upcoming, now),
      pinnedIds: {
        for (final Event event in visible)
          if (event.isPinned) event.id,
      },
      pendingDelete: pending,
      showEarlier: _showEarlier,
      earlierEvents: [
        for (final Event event in _earlierEvents)
          if (!upcomingIds.contains(event.id)) event,
      ],
      today: now,
      events: visible,
      selectedDay: selected,
      dayFiltered: _dayFiltered,
      monthView: _monthView,
      dayEvents: dayEvents,
    );
  }

  /// Commits a still-pending delete to the repository immediately (used
  /// when a new delete arrives, and when the cubit is closed so a pending
  /// delete is never silently lost).
  Future<void> _flushPendingDelete() async {
    final Event? pending = _pendingDelete;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    await _deleteEvent(pending.id);
  }

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _upcomingSubscription?.cancel();
    await _earlierSubscription?.cancel();
    return super.close();
  }
}
