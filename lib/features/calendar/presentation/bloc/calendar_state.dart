import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/agenda_group.dart';
import '../../domain/device_calendar_source.dart';
import '../../domain/entities/event.dart';

part 'calendar_state.freezed.dart';

/// UI state for `CalendarCubit` (calendar_cubit.dart).
@freezed
sealed class CalendarState with _$CalendarState {
  const factory CalendarState.loading() = CalendarLoading;

  /// [groups] are the upcoming events (excluding [pendingDelete]) bucketed
  /// TODAY / THIS WEEK / LATER (`groupEventsForAgenda`). [pinnedIds] is
  /// every visible pinned event's id, for the row pin-icon accent.
  /// [showEarlier] and [earlierEvents] back the "Earlier" expander: past
  /// events only load once it's tapped ([CalendarCubit.loadEarlier]).
  ///
  /// [events] is every visible event (before expansion into occurrences),
  /// for the week strip's dots. [selectedDay] is date-only; while
  /// [dayFiltered] the agenda shows only [dayEvents], the occurrences that
  /// cover it, instead of [groups]. [monthView] is the strip's expanded
  /// state.
  ///
  /// [deviceEvents] are the phone's events loaded for the months on show
  /// (read-only, never stored); [groups] and [dayEvents] already hold them
  /// as stand-in events, and [deviceById] maps such an event's id back to
  /// its [DeviceEvent].
  const factory CalendarState.loaded({
    required List<AgendaGroup> groups,
    required Set<String> pinnedIds,
    Event? pendingDelete,
    @Default(false) bool showEarlier,
    @Default(<Event>[]) List<Event> earlierEvents,
    required DateTime today,
    @Default(<Event>[]) List<Event> events,
    required DateTime selectedDay,
    @Default(false) bool dayFiltered,
    @Default(false) bool monthView,
    @Default(<Event>[]) List<Event> dayEvents,
    @Default(<DeviceEvent>[]) List<DeviceEvent> deviceEvents,
    @Default(<String, DeviceEvent>{}) Map<String, DeviceEvent> deviceById,
  }) = CalendarLoaded;

  const factory CalendarState.error() = CalendarError;
}
