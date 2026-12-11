import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_export_rules.dart';

final DateTime _now = DateTime(2026, 3, 15, 12);

Event _event({
  required DateTime start,
  DateTime? end,
  bool allDay = false,
  bool personal = false,
  String createdBy = 'me',
  RepeatRule rule = RepeatRule.never,
  DateTime? until,
}) => Event(
  id: 'e',
  title: 'T',
  startsAt: start,
  endsAt: end,
  allDay: allDay,
  isPersonal: personal,
  createdBy: createdBy,
  repeatRule: rule,
  repeatUntil: until,
  updatedAt: _now,
);

void main() {
  PhoneExportState state(Event e) => phoneExportState(e, 'me', _now);

  test('shared events and my own "just me" events are exported', () {
    final DateTime soon = DateTime(2026, 3, 20, 9);
    expect(state(_event(start: soon)), PhoneExportState.exported);
    expect(
      state(_event(start: soon, createdBy: 'partner')),
      PhoneExportState.exported,
    );
    expect(
      state(_event(start: soon, personal: true)),
      PhoneExportState.exported,
    );
  });

  test("the partner's \"just me\" events never are", () {
    expect(
      state(
        _event(
          start: DateTime(2026, 3, 20),
          personal: true,
          createdBy: 'partner',
        ),
      ),
      PhoneExportState.excluded,
    );
  });

  test('events that ended up to 30 days ago are still exported', () {
    final DateTime start = _now.subtract(const Duration(days: 29, hours: 2));
    expect(state(_event(start: start)), PhoneExportState.exported);
  });

  test('older ones age out', () {
    final DateTime start = _now.subtract(const Duration(days: 31));
    expect(state(_event(start: start)), PhoneExportState.agedOut);
  });

  test('the boundary is exactly 30 days after the end', () {
    // Ends (start + 1 h) exactly 30 days before now: aged out.
    final DateTime start = _now
        .subtract(const Duration(days: 30))
        .subtract(const Duration(hours: 1));
    expect(state(_event(start: start)), PhoneExportState.agedOut);
    expect(
      state(_event(start: start.add(const Duration(seconds: 1)))),
      PhoneExportState.exported,
    );
  });

  test('an all-day event counts its whole last day', () {
    final Event e = _event(
      start: DateTime(2026, 2, 10),
      end: DateTime(2026, 2, 13),
      allDay: true,
    );
    // Last day 13 Feb, ends at 14 Feb 00:00; 30 days (plus a DST hour)
    // later it has aged out.
    expect(obojeLastEnd(e), DateTime(2026, 2, 14));
    expect(state(e), PhoneExportState.exported);
    expect(
      phoneExportState(e, 'me', DateTime(2026, 3, 17)),
      PhoneExportState.agedOut,
    );
  });

  test('a series runs until its until day, or forever', () {
    final DateTime start = DateTime(2025, 1, 1, 9);
    expect(
      state(_event(start: start, rule: RepeatRule.weekly)),
      PhoneExportState.exported,
    );
    expect(obojeLastEnd(_event(start: start, rule: RepeatRule.weekly)), isNull);
    expect(
      state(
        _event(
          start: start,
          rule: RepeatRule.weekly,
          until: DateTime(2026, 3, 1),
        ),
      ),
      PhoneExportState.exported,
    );
    expect(
      state(
        _event(
          start: start,
          rule: RepeatRule.weekly,
          until: DateTime(2026, 1, 1),
        ),
      ),
      PhoneExportState.agedOut,
    );
  });

  test('the last occurrence of a series keeps its length', () {
    final Event e = _event(
      start: DateTime(2026, 1, 1, 9),
      end: DateTime(2026, 1, 1, 11),
      rule: RepeatRule.daily,
      until: DateTime(2026, 3, 15),
    );
    expect(obojeLastEnd(e), DateTime(2026, 3, 15, 11));
    expect(obojeHasEnded(e, DateTime(2026, 3, 15, 10)), isFalse);
    expect(obojeHasEnded(e, DateTime(2026, 3, 15, 11)), isTrue);
  });

  test('a repeating all-day event ends at midnight after its until day, '
      'across DST changes too', () {
    // Every until day of a year, so the zone's DST days are among them
    // whatever zone the test runs in.
    for (int day = 0; day < 366; day++) {
      final DateTime until = DateTime(2026, 1, 1 + day);
      for (final int length in <int>[1, 3]) {
        final Event e = _event(
          start: DateTime(2025, 12, 1),
          end: length == 1 ? null : DateTime(2025, 12, length),
          allDay: true,
          rule: RepeatRule.daily,
          until: until,
        );
        expect(
          obojeLastEnd(e),
          DateTime(until.year, until.month, until.day + length),
          reason: 'until $until, $length day(s)',
        );
      }
    }
  });

  test('an event has ended once its end has passed', () {
    final Event e = _event(start: DateTime(2026, 3, 15, 10));
    expect(obojeHasEnded(e, _now), isTrue);
    expect(obojeHasEnded(e, DateTime(2026, 3, 15, 10, 30)), isFalse);
    expect(
      obojeHasEnded(
        _event(start: DateTime(2025), rule: RepeatRule.yearly),
        _now,
      ),
      isFalse,
    );
  });
}
