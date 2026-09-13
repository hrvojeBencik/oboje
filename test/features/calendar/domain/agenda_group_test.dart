import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/features/calendar/domain/agenda_group.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';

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
}
