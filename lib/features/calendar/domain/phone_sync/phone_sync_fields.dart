import 'dart:convert';

import '../../../../core/db/converters.dart' show RepeatRule;
import '../../../../core/db/date_only.dart';
import '../device_calendar_source.dart';
import '../entities/event.dart';

/// How long a timed Oboje event without an end lasts in the phone.
const Duration phoneDefaultDuration = Duration(hours: 1);

/// The fields the two-way sync compares, normalised so the same event reads
/// the same on both sides and in every time zone:
///
/// - timed: [start] and [end] are UTC instants in whole seconds;
/// - all-day: [start] is the first local day and [end] the day after the
///   last (exclusive), both as `yyyy-MM-dd`;
/// - [title] trimmed, [location] trimmed with `''` read as `null`.
class PhoneSyncFields {
  const PhoneSyncFields({
    required this.allDay,
    required this.start,
    required this.end,
    required this.title,
    this.location,
  });

  final bool allDay;
  final String start;
  final String end;
  final String title;
  final String? location;

  List<Object?> _parts() => <Object?>[
    allDay ? 'd' : 't',
    start,
    end,
    title,
    location ?? '',
  ];

  /// Reads back what [deviceFingerprint] wrote, or `null` for anything else
  /// (an empty fingerprint after a relink, an older format).
  static PhoneSyncFields? decodeDevice(String fingerprint) {
    if (!fingerprint.startsWith('["d1"')) return null;
    try {
      final Object? parts = jsonDecode(fingerprint);
      if (parts is! List || parts.length != 6) return null;
      final String location = parts[5] as String;
      return PhoneSyncFields(
        allDay: parts[1] == 'd',
        start: parts[2] as String,
        end: parts[3] as String,
        title: parts[4] as String,
        location: location.isEmpty ? null : location,
      );
    } on Object {
      return null;
    }
  }
}

String _instant(DateTime t) {
  final int seconds = t.toUtc().millisecondsSinceEpoch ~/ 1000;
  return DateTime.fromMillisecondsSinceEpoch(
    seconds * 1000,
    isUtc: true,
  ).toIso8601String();
}

String _day(DateTime d) => formatDateOnly(d.year, d.month, d.day);

String? _cleanLocation(String? location) {
  final String? trimmed = location?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

/// The local midnight after the last day [event] covers (all-day only).
DateTime obojeAllDayEndExclusive(Event event) {
  final DateTime first = dateOnly(event.startsAt);
  final DateTime? endsAt = event.endsAt;
  final DateTime last = endsAt == null || endsAt.isBefore(first)
      ? first
      : dateOnly(endsAt);
  return DateTime(last.year, last.month, last.day + 1);
}

/// The end of a timed [event] in the phone: its own end, or start + 1 h
/// when it has none.
DateTime obojeTimedEnd(Event event) {
  final DateTime? endsAt = event.endsAt;
  if (endsAt != null && endsAt.isAfter(event.startsAt)) return endsAt;
  return event.startsAt.add(phoneDefaultDuration);
}

/// [event]'s synced fields.
PhoneSyncFields obojeSyncFields(Event event) {
  if (event.allDay) {
    return PhoneSyncFields(
      allDay: true,
      start: _day(event.startsAt),
      end: _day(obojeAllDayEndExclusive(event)),
      title: event.title.trim(),
      location: _cleanLocation(event.location),
    );
  }
  return PhoneSyncFields(
    allDay: false,
    start: _instant(event.startsAt),
    end: _instant(obojeTimedEnd(event)),
    title: event.title.trim(),
    location: _cleanLocation(event.location),
  );
}

/// [event]'s synced fields, read the same way as [obojeSyncFields].
PhoneSyncFields deviceSyncFields(DeviceEvent event) {
  if (event.allDay) {
    final DateTime first = dateOnly(event.start);
    DateTime end = dateOnly(event.end);
    if (!end.isAfter(first)) {
      end = DateTime(first.year, first.month, first.day + 1);
    }
    return PhoneSyncFields(
      allDay: true,
      start: _day(first),
      end: _day(end),
      title: event.title.trim(),
      location: _cleanLocation(event.location),
    );
  }
  final DateTime end = event.end.isBefore(event.start)
      ? event.start
      : event.end;
  return PhoneSyncFields(
    allDay: false,
    start: _instant(event.start),
    end: _instant(end),
    title: event.title.trim(),
    location: _cleanLocation(event.location),
  );
}

/// Fingerprint of the Oboje side: the synced fields plus the repeat rule
/// (a new rule must reach the phone too).
String obojeFingerprint(Event event) {
  final DateTime? until = event.repeatRule == RepeatRule.never
      ? null
      : event.repeatUntil;
  return jsonEncode(<Object?>[
    'o1',
    ...obojeSyncFields(event)._parts(),
    event.repeatRule.name,
    until == null ? '' : _day(until),
  ]);
}

/// Whether the Oboje fingerprint [fingerprint] was taken of a repeating
/// event; `null` when it cannot tell (empty after a relink).
bool? obojeFingerprintRepeats(String fingerprint) {
  if (!fingerprint.startsWith('["o1"')) return null;
  try {
    final Object? parts = jsonDecode(fingerprint);
    if (parts is! List || parts.length != 8) return null;
    return parts[6] != RepeatRule.never.name;
  } on Object {
    return null;
  }
}

/// Fingerprint of the phone side: the fields a pull may bring back.
String deviceFingerprint(DeviceEvent event) =>
    jsonEncode(<Object?>['d1', ...deviceSyncFields(event)._parts()]);
