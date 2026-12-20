import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/util/calendar_days.dart';
import '../entities/event.dart';
import 'phone_sync_fields.dart';

/// How far back an event may have ended and still be added to the phone.
const Duration phoneExportLookBack = Duration(days: 30);

/// Where an Oboje event stands for this phone's calendar copy.
enum PhoneExportState {
  /// Kept in the phone and synced both ways.
  exported,

  /// Ended more than [phoneExportLookBack] ago: a copy already in the phone
  /// stays as it is, no new one is added.
  agedOut,

  /// Never in this phone: the partner's "just me" event.
  excluded,
}

/// When [event]'s last occurrence ends: `null` for a series that never
/// ends.
DateTime? obojeLastEnd(Event event) {
  final DateTime end = event.allDay
      ? obojeAllDayEndExclusive(event)
      : obojeTimedEnd(event);
  if (event.repeatRule == RepeatRule.never) return end;
  final DateTime? until = event.repeatUntil;
  if (until == null) return null;
  final DateTime first = event.startsAt;
  if (event.allDay) {
    // In calendar days: a day across a DST change is not 24 hours long.
    final int days = calendarDaysBetween(first, end);
    return DateTime(until.year, until.month, until.day + days);
  }
  // The last occurrence starts on the until day at the series' time and
  // lasts as long as the first one.
  final DateTime lastStart = DateTime(
    until.year,
    until.month,
    until.day,
    first.hour,
    first.minute,
    first.second,
  );
  return lastStart.add(end.difference(first));
}

/// Whether [event] is over: its last occurrence ended at or before [now].
bool obojeHasEnded(Event event, DateTime now) {
  final DateTime? lastEnd = obojeLastEnd(event);
  return lastEnd != null && !lastEnd.isAfter(now);
}

/// [event]'s state for the user [me] at [now].
PhoneExportState phoneExportState(Event event, String? me, DateTime now) {
  if (event.isPersonal && event.createdBy != me) {
    return PhoneExportState.excluded;
  }
  final DateTime? lastEnd = obojeLastEnd(event);
  if (lastEnd != null && !lastEnd.isAfter(now.subtract(phoneExportLookBack))) {
    return PhoneExportState.agedOut;
  }
  return PhoneExportState.exported;
}
