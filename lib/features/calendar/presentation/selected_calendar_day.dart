import 'bloc/calendar_state.dart';

/// The day the agenda is filtered to, or `null` when no day is selected
/// (a new event then starts today).
DateTime? selectedCalendarDay(CalendarState state) =>
    state is CalendarLoaded && state.dayFiltered ? state.selectedDay : null;
