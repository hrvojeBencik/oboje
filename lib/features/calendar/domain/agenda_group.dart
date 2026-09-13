import 'entities/event.dart';

/// Which agenda section an [Event] falls into, matching `Calendar.dc.html`.
enum AgendaSection { today, thisWeek, later }

/// Every upcoming [Event] in the same [section], in the order
/// [CalendarCubit](../presentation/bloc/calendar_cubit.dart) received them
/// from `EventsRepository.watchUpcoming` (soonest first).
class AgendaGroup {
  const AgendaGroup({required this.section, required this.events});

  final AgendaSection section;
  final List<Event> events;
}

/// Buckets [events] (already sorted soonest-first by `watchUpcoming`) into
/// TODAY / THIS WEEK / LATER sections, omitting empty ones, per
/// `Calendar.dc.html`:
///
/// - TODAY: starts on [now]'s calendar date.
/// - THIS WEEK: starts within the next 7 calendar days after today (i.e.
///   tomorrow through 7 days from now, inclusive) — a rolling window, not
///   the current ISO week, so it means the same thing regardless of which
///   weekday [now] falls on.
/// - LATER: everything after that.
List<AgendaGroup> groupEventsForAgenda(List<Event> events, DateTime now) {
  final DateTime today = DateTime(now.year, now.month, now.day);
  final DateTime weekEnd = today.add(const Duration(days: 8));

  final List<Event> todayEvents = [];
  final List<Event> thisWeekEvents = [];
  final List<Event> laterEvents = [];

  for (final Event event in events) {
    final DateTime day = DateTime(
      event.startsAt.year,
      event.startsAt.month,
      event.startsAt.day,
    );
    if (!day.isAfter(today)) {
      todayEvents.add(event);
    } else if (day.isBefore(weekEnd)) {
      thisWeekEvents.add(event);
    } else {
      laterEvents.add(event);
    }
  }

  return [
    if (todayEvents.isNotEmpty)
      AgendaGroup(section: AgendaSection.today, events: todayEvents),
    if (thisWeekEvents.isNotEmpty)
      AgendaGroup(section: AgendaSection.thisWeek, events: thisWeekEvents),
    if (laterEvents.isNotEmpty)
      AgendaGroup(section: AgendaSection.later, events: laterEvents),
  ];
}
