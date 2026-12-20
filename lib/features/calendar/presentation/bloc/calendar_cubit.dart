import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../../../core/util/clock.dart';
import '../../data/phone_sync/phone_calendar_link_store.dart';
import '../../domain/agenda_group.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/device_events.dart';
import '../../domain/entities/event.dart';
import '../../domain/event_occurrences.dart';
import '../../domain/phone_sync/phone_event_mapping.dart';
import '../../domain/usecases/delete_event_use_case.dart';
import '../../domain/usecases/set_pinned_use_case.dart';
import '../../domain/usecases/watch_past_events_use_case.dart';
import '../../domain/usecases/watch_all_events_use_case.dart';
import '../selected_calendar_day.dart';
import 'calendar_state.dart';
import 'device_calendar_cubit.dart';

/// Drives `CalendarScreen`: the live events stream, expanded into
/// occurrences (`occurrencesInRange`) and bucketed by `groupEventsForAgenda`,
/// the week strip's selected day and week/month toggle, delete-with-undo (pattern from
/// `ListsCubit`, ../../../lists/presentation/bloc/lists_cubit.dart), pin
/// toggling and the lazily-loaded "Earlier" expander.
///
/// Events from the phone's own calendars (Settings > Phone calendars) are
/// read through [DeviceEventsCache], only for the months on show, and
/// merged in for display. They never touch the repository, so they are
/// never stored, synced, reminded or counted down. The calendar Oboje
/// exports to, and Oboje's copies in any other calendar, are left out: by
/// their url or marker, or by their link (a copy can lose both).
@injectable
class CalendarCubit extends Cubit<CalendarState> with WidgetsBindingObserver {
  CalendarCubit(
    this._watchAll,
    this._watchPast,
    this._deleteEvent,
    this._setPinned,
    this._clock,
    this._deviceCalendars,
    DeviceCalendarSource deviceSource,
    this._selectedDayStore,
    this._phoneLinks,
    this._current,
  ) : _deviceCache = DeviceEventsCache(deviceSource),
      super(const CalendarState.loading());

  final WatchAllEventsUseCase _watchAll;
  final WatchPastEventsUseCase _watchPast;
  final DeleteEventUseCase _deleteEvent;
  final SetPinnedUseCase _setPinned;
  final Clock _clock;
  final DeviceCalendarCubit _deviceCalendars;
  final DeviceEventsCache _deviceCache;
  final SelectedCalendarDayStore _selectedDayStore;
  final PhoneCalendarLinkStore _phoneLinks;
  final CurrentPartnership _current;

  /// Delay before a pending delete is actually sent to the repository.
  /// See `ListsCubit.undoDelay` for why this is mutable.
  static Duration undoDelay = kUndoDelay;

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
  StreamSubscription<DeviceCalendarState>? _deviceSubscription;
  int _deviceGeneration = -1;
  bool _observing = false;
  List<DeviceEvent> _deviceEvents = const <DeviceEvent>[];

  /// A day in each month the strip has shown, besides the agenda's own
  /// window, so their phone events are read too.
  final Set<DateTime> _deviceAnchors = <DateTime>{};

  /// Subscribes to the live upcoming-events stream. Safe to call again;
  /// the previous subscription is cancelled first.
  void start() {
    _startDeviceEvents();
    unawaited(_upcomingSubscription?.cancel());
    _upcomingSubscription = _watchAll().listen((List<Event> events) {
      _lastUpcoming = events;
      emit(_buildState());
    }, onError: (Object _, StackTrace _) => emit(const CalendarState.error()));
  }

  void _startDeviceEvents() {
    if (!_observing) {
      _observing = true;
      WidgetsBinding.instance.addObserver(this);
    }
    unawaited(_deviceSubscription?.cancel());
    _deviceSubscription = _deviceCalendars.stream.listen((
      DeviceCalendarState device,
    ) {
      if (device.generation == _deviceGeneration) return;
      _deviceGeneration = device.generation;
      _deviceCache.clear();
      unawaited(_refreshDeviceEvents());
    });
    // Reads the saved choice only; never asks for permission.
    unawaited(_deviceCalendars.load().then((_) => _refreshDeviceEvents()));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _deviceCalendars.state.active) {
      _deviceCache.clear();
      unawaited(_refreshDeviceEvents());
    }
  }

  /// Makes sure the phone events of the month containing [day] (and its
  /// neighbours, for the month grid's spill-over days) are loaded. Called
  /// as the strip pages.
  void showDeviceEventsAround(DateTime day) {
    final DateTime anchor = DateTime(day.year, day.month);
    if (!_deviceAnchors.add(anchor)) return;
    unawaited(_refreshDeviceEvents());
  }

  /// The phone events for what is on screen: the agenda window (today to
  /// [repeatHorizon]), the selected day's month and every month the strip
  /// visited, each with a month either side. Cached per month.
  Future<void> _refreshDeviceEvents() async {
    if (isClosed) return;
    final DeviceCalendarState device = _deviceCalendars.state;
    List<DeviceEvent> events = const <DeviceEvent>[];
    if (device.active && device.shownIds.isNotEmpty) {
      final DateTime now = _clock.now().toLocal();
      final DateTime today = dateOnly(now);
      final DateTime selected = _selectedDay ?? today;
      final Set<DateTime> anchors = <DateTime>{
        DateTime(selected.year, selected.month),
        ..._deviceAnchors,
      };
      final List<(DateTime, DateTime)> windows = <(DateTime, DateTime)>[
        (today, today.add(repeatHorizon)),
        for (final DateTime a in anchors)
          (DateTime(a.year, a.month - 1), DateTime(a.year, a.month + 2)),
      ];
      final Set<String> linked = await _linkedCopies();
      final Map<String, DeviceEvent> unique = <String, DeviceEvent>{};
      for (final (DateTime from, DateTime to) in windows) {
        for (final DeviceEvent e in await _deviceCache.range(
          from,
          to,
          device.shownIds,
        )) {
          // Oboje's own copies (the export) are already on show as Oboje
          // events: wherever they ended up, never twice.
          if (obojeEventIdOf(e) != null) continue;
          if (linked.contains(e.eventId) || linked.contains(e.id)) continue;

          unique[e.id] = e;
        }
      }
      events = unique.values.toList();
    }
    if (isClosed) return;
    // A stale answer (selection changed while reading) is dropped.
    if (_deviceCalendars.state.generation != _deviceGeneration &&
        _deviceGeneration != -1) {
      return;
    }
    _deviceEvents = events;
    if (state is CalendarLoaded) emit(_buildState());
  }

  /// The phone ids of this space's exported copies (empty when unknown).
  Future<Set<String>> _linkedCopies() async {
    final String? partnershipId = _current.partnershipId;
    if (partnershipId == null) return const <String>{};
    try {
      return await _phoneLinks.deviceEventIdsOf(partnershipId);
    } catch (error) {
      debugPrint('CalendarCubit: reading phone links failed: $error');
      return const <String>{};
    }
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
    final DateTime d = dateOnly(day.toLocal());
    _selectedDay = d;
    _dayFiltered = true;
    _selectedDayStore.set(d);
    if (state is CalendarLoaded) emit(_buildState());
    showDeviceEventsAround(d);
  }

  /// Back to today with the full upcoming agenda.
  void goToToday() {
    _selectedDay = null;
    _dayFiltered = false;
    _selectedDayStore.set(null);
    if (state is CalendarLoaded) emit(_buildState());
    unawaited(_refreshDeviceEvents());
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
    final DateTime now = _clock.now().toLocal();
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
    final List<Event> upcoming = <Event>[];
    for (final Event event in visible) {
      final List<EventOccurrence> occs = occurrencesInRange(
        event,
        from,
        event.repeatRule == RepeatRule.never ? farFuture : horizon,
      );
      if (occs.isNotEmpty) {
        for (final EventOccurrence o in occs) {
          upcoming.add(o.toEvent());
        }
      } else if (event.repeatRule == RepeatRule.yearly) {
        // Yearly events more than 90 days away would otherwise vanish from the
        // agenda and fall through to "Earlier" as a past event.
        final EventOccurrence? next = nextOccurrence(event, from);
        if (next != null) upcoming.add(next.toEvent());
      }
    }
    final Map<String, DeviceEvent> deviceById = <String, DeviceEvent>{};
    for (final DeviceEvent e in _deviceEvents) {
      final Event stand = deviceEventAsEvent(e);
      deviceById[stand.id] = e;
      if (e.end.isAfter(from) && e.start.isBefore(horizon)) {
        upcoming.add(stand);
      }
    }
    upcoming.sort((Event a, Event b) => a.startsAt.compareTo(b.startsAt));
    final Set<String> upcomingIds = {for (final Event e in upcoming) e.id};

    final List<Event> dayEvents = !_dayFiltered
        ? const <Event>[]
        : (<Event>[
            for (final EventOccurrence o
                in occurrencesByDay(visible, selected, selected)[selected] ??
                    const <EventOccurrence>[])
              o.toEvent(),
            for (final DeviceEvent e
                in deviceEventsByDay(
                      _deviceEvents,
                      selected,
                      selected,
                    )[selected] ??
                    const <DeviceEvent>[])
              deviceEventAsEvent(e),
          ]..sort((Event a, Event b) {
            if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
            return a.startsAt.compareTo(b.startsAt);
          }));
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
          if (!upcomingIds.contains(event.id) &&
              (event.repeatRule == RepeatRule.never ||
                  nextOccurrence(event, from) == null))
            event,
      ],
      today: now,
      events: visible,
      selectedDay: selected,
      dayFiltered: _dayFiltered,
      monthView: _monthView,
      dayEvents: dayEvents,
      deviceEvents: _deviceEvents,
      deviceById: deviceById,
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
    _selectedDayStore.set(null);
    await _flushPendingDelete();
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    await _deviceSubscription?.cancel();
    await _upcomingSubscription?.cancel();
    await _earlierSubscription?.cancel();
    return super.close();
  }
}
