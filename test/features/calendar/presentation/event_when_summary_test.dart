import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/l10n/app_localizations_en.dart';
import 'package:oboje_app/features/calendar/presentation/bloc/add_event_state.dart';
import 'package:oboje_app/features/calendar/presentation/event_when_summary.dart';

void main() {
  final AppLocalizationsEn l10n = AppLocalizationsEn();
  // Wednesday 18 November 2026, 10:00.
  final DateTime now = DateTime(2026, 11, 18, 10);

  String summary(AddEventEditing s) => eventWhenSummary(l10n, s, now);

  test('today and tomorrow with a time range', () {
    expect(
      summary(
        AddEventEditing(
          title: '',
          startsAt: DateTime(2026, 11, 18, 19),
          endsAt: DateTime(2026, 11, 18, 20),
        ),
      ),
      'Today · 19:00 – 20:00',
    );
    expect(
      summary(
        AddEventEditing(
          title: '',
          startsAt: DateTime(2026, 11, 19, 19),
          endsAt: DateTime(2026, 11, 19, 20),
        ),
      ),
      'Tomorrow · 19:00 – 20:00',
    );
  });

  test('start only, other day, other year', () {
    expect(
      summary(AddEventEditing(title: '', startsAt: DateTime(2026, 11, 21, 8))),
      'Sat 21 Nov · 08:00',
    );
    expect(
      summary(AddEventEditing(title: '', startsAt: DateTime(2027, 1, 4, 8))),
      'Mon 4 Jan 2027 · 08:00',
    );
  });

  test('overnight end names the end day', () {
    expect(
      summary(
        AddEventEditing(
          title: '',
          startsAt: DateTime(2026, 11, 21, 22),
          endsAt: DateTime(2026, 11, 22, 1),
        ),
      ),
      'Sat 21 Nov · 22:00 – Sun 22 Nov 01:00',
    );
  });

  test('all-day, single and multi-day', () {
    expect(
      summary(
        AddEventEditing(
          title: '',
          startsAt: DateTime(2026, 11, 21),
          allDay: true,
        ),
      ),
      'Sat 21 Nov · All day',
    );
    expect(
      summary(
        AddEventEditing(
          title: '',
          startsAt: DateTime(2026, 11, 21),
          endsAt: DateTime(2026, 11, 23),
          allDay: true,
        ),
      ),
      'Sat 21 Nov – Mon 23 Nov · All day',
    );
  });

  test('repeating, with and without until', () {
    final AddEventEditing weekly = AddEventEditing(
      title: '',
      startsAt: DateTime(2026, 11, 23, 19),
      endsAt: DateTime(2026, 11, 23, 20),
      repeatRule: RepeatRule.weekly,
    );
    expect(summary(weekly), 'Every week · from Mon 23 Nov · 19:00 – 20:00');
    expect(
      summary(weekly.copyWith(repeatUntil: DateTime(2026, 12, 31))),
      'Every week · from Mon 23 Nov · 19:00 – 20:00 · until Thu 31 Dec',
    );
    expect(
      summary(weekly.copyWith(repeatRule: RepeatRule.everyTwoWeeks)),
      startsWith('Every 2 weeks · from'),
    );
  });

  test('DST spring-forward and UTC timestamps near midnight', () {
    final DateTime beforeDst = DateTime(2026, 3, 28, 22, 0);
    expect(
      eventDayLabel(l10n, DateTime(2026, 3, 29, 10, 0), beforeDst),
      'Tomorrow',
    );
    expect(
      eventDayLabel(l10n, DateTime(2026, 3, 30, 10, 0), beforeDst),
      'Mon 30 Mar',
    );
    // UTC instant whose local calendar day is tomorrow (00:30 local).
    final DateTime tomorrowEarlyUtc = DateTime(2026, 3, 29, 0, 30).toUtc();
    expect(eventDayLabel(l10n, tomorrowEarlyUtc, beforeDst), 'Tomorrow');
  });
}
