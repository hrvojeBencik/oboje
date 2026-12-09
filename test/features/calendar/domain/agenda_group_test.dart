import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/features/calendar/domain/agenda_group.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';

Event _event(String id, DateTime startsAt) => Event(
  id: id,
  title: id,
  startsAt: startsAt,
  createdBy: 'u1',
  updatedAt: startsAt,
);

void main() {
  final DateTime now = DateTime(2026, 3, 15, 9);

  test('empty input produces no groups', () {
    expect(groupEventsForAgenda(const [], now), isEmpty);
  });

  test('an event starting today goes in the today section', () {
    final groups = groupEventsForAgenda([
      _event('e1', DateTime(2026, 3, 15, 18)),
    ], now);

    expect(groups, hasLength(1));
    expect(groups.single.section, AgendaSection.today);
  });

  test('events within the next 7 days go in the this-week section', () {
    final groups = groupEventsForAgenda([
      _event('tomorrow', DateTime(2026, 3, 16)),
      _event('day7', DateTime(2026, 3, 22)),
    ], now);

    expect(groups, hasLength(1));
    expect(groups.single.section, AgendaSection.thisWeek);
    expect(groups.single.events.map((e) => e.id), ['tomorrow', 'day7']);
  });

  test('an event more than 7 days out goes in the later section', () {
    final groups = groupEventsForAgenda([
      _event('day8', DateTime(2026, 3, 23)),
      _event('nextMonth', DateTime(2026, 4, 20)),
    ], now);

    expect(groups, hasLength(1));
    expect(groups.single.section, AgendaSection.later);
  });

  test(
    'sections appear in today/thisWeek/later order, omitting empty ones',
    () {
      final groups = groupEventsForAgenda([
        _event('far', DateTime(2026, 4, 1)),
        _event('today', DateTime(2026, 3, 15, 8)),
      ], now);

      expect(groups.map((g) => g.section), [
        AgendaSection.today,
        AgendaSection.later,
      ]);
    },
  );

  test('preserves the input (soonest-first) order within a section', () {
    final groups = groupEventsForAgenda([
      _event('first', DateTime(2026, 3, 15, 8)),
      _event('second', DateTime(2026, 3, 15, 20)),
    ], now);

    expect(groups.single.events.map((e) => e.id), ['first', 'second']);
  });

  test(
    'spring-forward DST week: an event 8 calendar days out goes in later, '
    'not thisWeek',
    () {
      // 2026-03-29 is spring-forward in Europe/Belgrade (23-hour day).
      final DateTime dstWeekNow = DateTime(2026, 3, 22, 10);
      final groups = groupEventsForAgenda([
        _event('day7', DateTime(2026, 3, 29, 0)),
        _event('day8', DateTime(2026, 3, 30, 0)),
      ], dstWeekNow);

      expect(groups, hasLength(2));
      expect(groups[0].section, AgendaSection.thisWeek);
      expect(groups[0].events.map((e) => e.id), ['day7']);
      expect(groups[1].section, AgendaSection.later);
      expect(groups[1].events.map((e) => e.id), ['day8']);
    },
  );

  test(
    'UTC event near midnight is bucketed by its local calendar day',
    () {
      final DateTime localNow = DateTime(2026, 3, 15, 10);
      final DateTime tomorrowLocalAsUtc = DateTime(2026, 3, 16, 0, 30).toUtc();
      final groups = groupEventsForAgenda([
        _event('tomorrow', tomorrowLocalAsUtc),
      ], localNow);

      expect(groups.single.section, AgendaSection.thisWeek);
    },
  );
}
