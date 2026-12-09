import 'package:injectable/injectable.dart';

import 'bloc/calendar_state.dart';

/// The day the agenda is filtered to, or `null` when no day is selected
/// (a new event then starts today).
DateTime? selectedCalendarDay(CalendarState state) =>
    state is CalendarLoaded && state.dayFiltered ? state.selectedDay : null;

/// Remembers the calendar tab's currently filtered day in memory so the
/// bottom-bar Quick-Add FAB ("Event") respects a picked date just like the
/// calendar screen's own "+" button does. Mirrors `LastUsedList`.
@lazySingleton
class SelectedCalendarDayStore {
  DateTime? _day;

  /// The day currently selected on the Calendar tab, or `null` when the
  /// agenda is unfiltered.
  DateTime? get day => _day;

  /// Records [day] as the currently selected calendar day (`null` to clear).
  void set(DateTime? day) => _day = day;
}
