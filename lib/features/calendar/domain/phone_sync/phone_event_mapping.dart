import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../device_calendar_source.dart';
import '../entities/event.dart';
import 'phone_sync_fields.dart';

/// The link an exported event carries back to Oboje.
String obojeEventUrl(String eventId) => 'oboje://calendar?event=$eventId';

/// The last line of an exported event's notes. Google does not sync an
/// Android event's url and some servers drop it, so the id also rides in
/// the notes.
String obojeMarkerLine(String eventId) => 'Oboje · ${obojeEventUrl(eventId)}';

final RegExp _link = RegExp(r'oboje://calendar\?event=([A-Za-z0-9_\-]+)');

/// The Oboje event id [event] is a copy of (by its url, else by the marker
/// in its notes), or `null` when it is not an Oboje export.
String? obojeEventIdOf(DeviceEvent event) {
  final String? url = event.url;
  if (url != null && url.startsWith('oboje://calendar?event=')) {
    final Match? m = _link.firstMatch(url);
    if (m != null) return m.group(1);
  }
  final String? notes = event.description;
  if (notes == null) return null;
  final Iterable<Match> all = _link.allMatches(notes);
  return all.isEmpty ? null : all.last.group(1);
}

/// Whether [event]'s notes still carry the marker of [eventId].
bool hasObojeMarker(DeviceEvent event, String eventId) =>
    (event.description ?? '').contains(obojeEventUrl(eventId));

/// [notes] with the marker of [eventId] as the last line: anything the user
/// wrote stays, an old marker line is replaced.
String notesWithMarker(String? notes, String eventId) {
  final List<String> lines = <String>[
    for (final String line in (notes ?? '').split('\n'))
      if (!_link.hasMatch(line)) line,
  ];
  while (lines.isNotEmpty && lines.last.trim().isEmpty) {
    lines.removeLast();
  }
  return <String>[...lines, obojeMarkerLine(eventId)].join('\n');
}

/// [rule] as the phone's repeat, with Oboje's inclusive [until] day as the
/// platform's `UNTIL`: the last second of that day for a timed series (in
/// UTC), the day itself at UTC midnight for an all-day one.
DeviceRepeat? deviceRepeatFor(
  RepeatRule rule, {
  DateTime? until,
  required bool allDay,
}) {
  final DateTime? end = until == null
      ? null
      : allDay
      ? DateTime.utc(until.year, until.month, until.day)
      : DateTime(until.year, until.month, until.day, 23, 59, 59).toUtc();
  return switch (rule) {
    RepeatRule.never => null,
    RepeatRule.daily => DeviceRepeat(DeviceRepeatFrequency.daily, until: end),
    RepeatRule.weekly => DeviceRepeat(DeviceRepeatFrequency.weekly, until: end),
    RepeatRule.everyTwoWeeks => DeviceRepeat(
      DeviceRepeatFrequency.weekly,
      interval: 2,
      until: end,
    ),
    RepeatRule.monthly => DeviceRepeat(
      DeviceRepeatFrequency.monthly,
      until: end,
    ),
    RepeatRule.yearly => DeviceRepeat(DeviceRepeatFrequency.yearly, until: end),
  };
}

/// The other way: a phone repeat as Oboje's rule and inclusive last day, or
/// `null` when Oboje has no such rule (every 3 days, every 2 months...).
({RepeatRule rule, DateTime? until})? obojeRepeatFor(
  DeviceRepeat? repeat, {
  required bool allDay,
}) {
  if (repeat == null) return (rule: RepeatRule.never, until: null);
  final RepeatRule? rule = switch ((repeat.frequency, repeat.interval)) {
    (DeviceRepeatFrequency.daily, 1) => RepeatRule.daily,
    (DeviceRepeatFrequency.weekly, 1) => RepeatRule.weekly,
    (DeviceRepeatFrequency.weekly, 2) => RepeatRule.everyTwoWeeks,
    (DeviceRepeatFrequency.monthly, 1) => RepeatRule.monthly,
    (DeviceRepeatFrequency.yearly, 1) => RepeatRule.yearly,
    _ => null,
  };
  if (rule == null) return null;
  final DateTime? until = repeat.until;
  if (until == null) return (rule: rule, until: null);
  final DateTime day = allDay ? until.toUtc() : until.toLocal();
  return (rule: rule, until: dateOnly(day));
}

/// What a copy of [event] looks like in the phone. [notes] are the copy's
/// current notes when known (kept, with the marker re-added); `null` writes
/// just the marker.
DeviceEventDraft deviceDraftFor(Event event, {String? notes}) {
  final DateTime start = event.allDay
      ? dateOnly(event.startsAt)
      : event.startsAt;
  final DateTime end = event.allDay
      ? obojeAllDayEndExclusive(event)
      : obojeTimedEnd(event);
  final String? location = event.location?.trim();
  return DeviceEventDraft(
    title: event.title.trim(),
    start: start,
    end: end,
    allDay: event.allDay,
    location: (location == null || location.isEmpty) ? null : location,
    description: notesWithMarker(notes, event.id),
    url: obojeEventUrl(event.id),
    repeat: deviceRepeatFor(
      event.repeatRule,
      until: event.repeatUntil,
      allDay: event.allDay,
    ),
  );
}
