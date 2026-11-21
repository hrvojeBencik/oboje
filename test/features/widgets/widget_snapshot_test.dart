import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/features/widgets/domain/widget_snapshot.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _hr = lookupAppLocalizations(const Locale('hr'));
final DateTime _now = DateTime(2026, 11, 17, 10);

Map<String, Object?> _build(WidgetInput input, [AppLocalizations? l10n]) =>
    WidgetSnapshot.build(input, l10n ?? _en);

Map<String, Object?> _map(Object? value) => value! as Map<String, Object?>;

void main() {
  group('locked (no Oboje Plus)', () {
    test('shows the unlock message and carries no data', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          locked: true,
          now: _now,
          partnerName: 'Ana',
          balance: 150000,
          nextEvent: (title: 'Dinner', startsAt: _now, allDay: false),
          list: (id: 'l1', name: 'Groceries', openItems: const ['Milk']),
        ),
      );
      expect(s['locked'], true);
      expect(s['paired'], false);
      expect(s['balance'], isNull);
      expect(s['next'], isNull);
      expect(s['list'], isNull);
      expect(_map(s['strings'])['notPaired'], 'Unlock with Oboje Plus');
      final String json = jsonEncode(s);
      expect(json, isNot(contains('Ana')));
      expect(json, isNot(contains('Milk')));
    });

    test('not locked keeps the data', () {
      final Map<String, Object?> s = _build(
        WidgetInput(paired: true, now: _now, partnerName: 'Ana', balance: 100),
      );
      expect(s['paired'], true);
      expect(s.containsKey('locked'), isFalse);
      expect(s['balance'], isNotNull);
    });
  });

  group('balance sentence', () {
    test('partner owes the user, first name only', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          now: _now,
          partnerName: 'Ana Horvat',
          balance: 4280,
        ),
      );
      expect(_map(s['balance'])['text'], 'Ana owes you €42,80');
      expect(_map(s['balance'])['state'], 'owed');
    });

    test('the user owes the partner', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          now: _now,
          partnerName: 'Ana',
          balance: -1250,
        ),
      );
      expect(_map(s['balance'])['text'], 'You owe Ana €12,50');
      expect(_map(s['balance'])['state'], 'owe');
    });

    test('all square', () {
      final Map<String, Object?> s = _build(
        WidgetInput(paired: true, now: _now, partnerName: 'Ana'),
      );
      expect(_map(s['balance'])['text'], "You're all square");
      expect(_map(s['balance'])['state'], 'square');
    });

    test('a missing partner name falls back to the former-partner label', () {
      final Map<String, Object?> s = _build(
        WidgetInput(paired: true, now: _now, balance: 100),
      );
      expect(_map(s['balance'])['text'], '${_en.formerPartner} owes you €1,00');
    });

    test('Croatian text and currency formatting', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          now: _now,
          partnerName: 'Ana',
          balance: 150000,
          currency: 'EUR',
        ),
        _hr,
      );
      expect(_map(s['balance'])['text'], 'Ana ti duguje €1.500,00');
    });
  });

  group('next event', () {
    WidgetInput withEvent(DateTime start, {bool allDay = false}) => WidgetInput(
      paired: true,
      now: _now,
      nextEvent: (title: 'Trip to Rome', startsAt: start, allDay: allDay),
    );

    test('counts calendar days', () {
      final Map<String, Object?> s = _build(withEvent(DateTime(2026, 11, 23)));
      expect(_map(s['next'])['text'], 'Trip to Rome · in 6 days');
      expect(_map(s['next'])['title'], 'Trip to Rome');
    });

    test('tomorrow, today and singular day', () {
      expect(
        _map(_build(withEvent(DateTime(2026, 11, 18, 23)))['next'])['when'],
        'tomorrow',
      );
      expect(
        _map(_build(withEvent(DateTime(2026, 11, 17, 18)))['next'])['when'],
        'today',
      );
      expect(
        _map(
          _build(withEvent(DateTime(2026, 11, 17), allDay: true))['next'],
        )['when'],
        'today',
      );
    });

    test('a timed event that already started reads "now"', () {
      expect(
        _map(_build(withEvent(DateTime(2026, 11, 17, 9)))['next'])['when'],
        'now',
      );
    });

    test('carries the text for each day until the event, so the widgets '
        'stay right after midnight without the app running', () {
      final Map<String, Object?> s = _build(
        withEvent(DateTime(2026, 11, 19, 18)),
      );
      final List<Object?> days = _map(s['next'])['days']! as List<Object?>;
      expect(days.map((Object? d) => _map(d)['day']).toList(), <String>[
        '2026-11-17',
        '2026-11-18',
        '2026-11-19',
      ]);
      expect(days.map((Object? d) => _map(d)['text']).toList(), <String>[
        'Trip to Rome · in 2 days',
        'Trip to Rome · tomorrow',
        'Trip to Rome · today',
      ]);
    });

    test('a far event caps the per-day texts at a week', () {
      final Map<String, Object?> s = _build(withEvent(DateTime(2026, 12, 24)));
      final List<Object?> days = _map(s['next'])['days']! as List<Object?>;
      expect(days, hasLength(widgetCountdownDays));
      expect(_map(days.first)['text'], 'Trip to Rome · in 37 days');
    });

    test('no event leaves next null', () {
      expect(_build(WidgetInput(paired: true, now: _now))['next'], isNull);
    });

    test('Croatian plural', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          now: _now,
          nextEvent: (
            title: 'Rim',
            startsAt: DateTime(2026, 11, 22),
            allDay: true,
          ),
        ),
        _hr,
      );
      expect(_map(s['next'])['text'], 'Rim · za 5 dana');
    });
  });

  group('shopping list', () {
    WidgetInput withItems(List<String> items) => WidgetInput(
      paired: true,
      now: _now,
      list: (id: 'list-1', name: 'Groceries', openItems: items),
    );

    test('caps at five items with "+N more"', () {
      final Map<String, Object?> list = _map(
        _build(
          withItems(<String>['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h']),
        )['list'],
      );
      expect(list['id'], 'list-1');
      expect(list['name'], 'Groceries');
      expect(list['items'], <String>['a', 'b', 'c', 'd', 'e']);
      expect(list['more'], '+3 more');
      expect(list['total'], 8);
    });

    test('exactly five items has no "more"', () {
      final Map<String, Object?> list = _map(
        _build(withItems(<String>['a', 'b', 'c', 'd', 'e']))['list'],
      );
      expect(list['items'], hasLength(5));
      expect(list['more'], isNull);
    });

    test('an empty list keeps its name and no items', () {
      final Map<String, Object?> list = _map(
        _build(withItems(const <String>[]))['list'],
      );
      expect(list['items'], isEmpty);
      expect(list['more'], isNull);
    });

    test('no list yet', () {
      expect(_build(WidgetInput(paired: true, now: _now))['list'], isNull);
    });
  });

  group('empty states and privacy', () {
    test('not paired ignores everything else and carries the text', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: false,
          now: _now,
          partnerName: 'Ana',
          balance: 500,
          list: (id: 'x', name: 'Secret', openItems: <String>['y']),
        ),
      );
      expect(s['paired'], false);
      expect(s['balance'], isNull);
      expect(s['next'], isNull);
      expect(s['list'], isNull);
      expect(_map(s['strings'])['notPaired'], 'Not paired yet');
      expect(_map(s['strings'])['noLists'], 'No lists yet');
    });

    test('the encoded JSON holds no full name or email', () {
      final String json = WidgetSnapshot.encode(
        WidgetInput(
          paired: true,
          now: _now,
          partnerName: 'Ana Horvat',
          balance: 100,
        ),
        _en,
      );
      expect(json, isNot(contains('Horvat')));
      expect(json, isNot(contains('@')));
      expect((jsonDecode(json) as Map<String, Object?>)['v'], 1);
    });
  });
}
