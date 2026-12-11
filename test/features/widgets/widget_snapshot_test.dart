import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/features/widgets/domain/widget_snapshot.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _hr = lookupAppLocalizations(const Locale('hr'));
final DateTime _now = DateTime(2026, 11, 17, 10);

Map<String, Object?> _build(WidgetInput input, [AppLocalizations? l10n]) =>
    WidgetSnapshot.build(input, l10n ?? _en);

WidgetEventInput _event(
  String title,
  DateTime startsAt, {
  String id = 'ev',
  DateTime? endsAt,
  bool allDay = false,
  String? location,
  bool personal = false,
}) => (
  id: id,
  title: title,
  startsAt: startsAt,
  endsAt: endsAt,
  allDay: allDay,
  location: location,
  personal: personal,
);

Map<String, Object?> _map(Object? value) => value! as Map<String, Object?>;

void main() {
  setUpAll(() => initializeDateFormatting());

  group('locked (no Oboje Plus)', () {
    test('shows the unlock message and carries no data', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          locked: true,
          now: _now,
          events: <WidgetEventInput>[_event('Dinner', _now)],
          list: (id: 'l1', name: 'Groceries', openItems: const ['Milk']),
        ),
      );
      expect(s['locked'], true);
      expect(s['paired'], false);
      expect(s['events'], isEmpty);
      expect(s['list'], isNull);
      expect(_map(s['strings'])['notPaired'], 'Unlock with Oboje Plus');
      final String json = jsonEncode(s);
      expect(json, isNot(contains('Dinner')));
      expect(json, isNot(contains('Milk')));
    });

    test('not locked keeps the data', () {
      final Map<String, Object?> s = _build(
        WidgetInput(
          paired: true,
          now: _now,
          events: <WidgetEventInput>[_event('Dinner', _now)],
        ),
      );
      expect(s['paired'], true);
      expect(s.containsKey('locked'), isFalse);
      expect(s['events'], hasLength(1));
    });
  });

  group('upcoming events', () {
    WidgetInput withEvents(List<WidgetEventInput> events) =>
        WidgetInput(paired: true, now: _now, events: events);

    List<Map<String, Object?>> events(Map<String, Object?> s) =>
        <Map<String, Object?>>[
          for (final Object? e in s['events']! as List<Object?>) _map(e),
        ];

    test('carries title, id, location, date, time and personal flag', () {
      final Map<String, Object?> e = events(
        _build(
          withEvents(<WidgetEventInput>[
            _event(
              'Trip to Rome',
              DateTime(2026, 11, 23, 18, 30),
              id: 'ev-1',
              location: 'Fiumicino',
              personal: true,
            ),
          ]),
        ),
      ).single;
      expect(e['id'], 'ev-1');
      expect(e['title'], 'Trip to Rome');
      expect(e['location'], 'Fiumicino');
      expect(e['date'], 'Mon, 23 Nov');
      expect(e['time'], '18:30');
      expect(e['allDay'], false);
      expect(e['personal'], true);
      expect(e['day'], '2026-11-23');
    });

    test('an all-day event reads "All day" instead of a time', () {
      final Map<String, Object?> e = events(
        _build(
          withEvents(<WidgetEventInput>[
            _event('Holiday', DateTime(2026, 11, 20), allDay: true),
          ]),
        ),
      ).single;
      expect(e['time'], 'All day');
      expect(e['allDay'], true);
      expect(e.containsKey('endDay'), isFalse);
    });

    test('an ongoing multi-day all-day event carries endDay and Today across remaining days', () {
      // _now is 2026-11-17 10:00; trip runs 2026-11-16 through 2026-11-19.
      final Map<String, Object?> e = events(
        _build(
          withEvents(<WidgetEventInput>[
            _event(
              'Trip',
              DateTime(2026, 11, 16),
              endsAt: DateTime(2026, 11, 19),
              allDay: true,
            ),
          ]),
        ),
      ).single;
      expect(e['day'], '2026-11-16');
      expect(e['endDay'], '2026-11-19');
      expect(e['when'], 'Today');
      final List<Object?> days = e['days']! as List<Object?>;
      expect(days.map((Object? d) => _map(d)['day']).toList(), <String>[
        '2026-11-17',
        '2026-11-18',
        '2026-11-19',
      ]);
      expect(days.map((Object? d) => _map(d)['when']).toList(), <String>[
        'Today',
        'Today',
        'Today',
      ]);
    });

    test('counts calendar days: today, tomorrow, in N days', () {
      String when(DateTime start, {bool allDay = false}) =>
          events(
                _build(
                  withEvents(<WidgetEventInput>[
                    _event('x', start, allDay: allDay),
                  ]),
                ),
              ).single['when']!
              as String;
      expect(when(DateTime(2026, 11, 17, 18)), 'Today');
      expect(when(DateTime(2026, 11, 17), allDay: true), 'Today');
      expect(when(DateTime(2026, 11, 18, 23)), 'Tomorrow');
      expect(when(DateTime(2026, 11, 19)), 'In 2 days');
      expect(when(DateTime(2026, 12, 24)), 'In 37 days');
    });

    test('carries the countdown for each day until the event, so the '
        'widgets stay right after midnight without the app running', () {
      final Map<String, Object?> e = events(
        _build(
          withEvents(<WidgetEventInput>[
            _event('Trip', DateTime(2026, 11, 19, 18)),
          ]),
        ),
      ).single;
      final List<Object?> days = e['days']! as List<Object?>;
      expect(days.map((Object? d) => _map(d)['day']).toList(), <String>[
        '2026-11-17',
        '2026-11-18',
        '2026-11-19',
      ]);
      expect(days.map((Object? d) => _map(d)['when']).toList(), <String>[
        'In 2 days',
        'Tomorrow',
        'Today',
      ]);
    });

    test('a far event caps the per-day countdowns at a week', () {
      final Map<String, Object?> e = events(
        _build(
          withEvents(<WidgetEventInput>[_event('Far', DateTime(2026, 12, 24))]),
        ),
      ).single;
      expect(e['days'], hasLength(widgetCountdownDays));
    });

    test('keeps at most $widgetMaxEvents events, in the order given', () {
      final List<Map<String, Object?>> out = events(
        _build(
          withEvents(<WidgetEventInput>[
            for (int i = 0; i < 12; i++)
              _event('E$i', DateTime(2026, 11, 18 + i), id: 'id$i'),
          ]),
        ),
      );
      expect(out.map((Map<String, Object?> e) => e['id']), <String>[
        for (int i = 0; i < widgetMaxEvents; i++) 'id$i',
      ]);
      expect(out, hasLength(8));
    });

    test('carries Upcoming widget strings and day rollover labels', () {
      final Map<String, Object?> strings = _map(
        _build(WidgetInput(paired: true, now: _now))['strings'],
      );
      expect(strings['upcomingTitle'], 'Upcoming');
      expect(strings['nothingPlanned'], 'Nothing planned');
      expect(strings['addDateHint'], 'Add a date');
      expect(strings['today'], 'Today');
      expect(strings['tomorrow'], 'Tomorrow');
      expect(strings['justMe'], 'Just me');

      final Map<String, Object?> hrStrings = _map(
        _build(WidgetInput(paired: true, now: _now), _hr)['strings'],
      );
      expect(hrStrings['upcomingTitle'], 'Nadolazeće');
      expect(hrStrings['nothingPlanned'], 'Ništa nije planirano');
      expect(hrStrings['addDateHint'], 'Dodaj datum');
      expect(hrStrings['today'], 'Danas');
      expect(hrStrings['tomorrow'], 'Sutra');
      expect(hrStrings['justMe'], 'Samo ja');
      expect(hrStrings['locale'], 'hr');
      expect(hrStrings['inDaysOne'], 'Za {n} dan');
      expect(hrStrings['inDaysFew'], 'Za {n} dana');
      expect(hrStrings['inDaysOther'], 'Za {n} dana');
    });

    test('ships localized in-days plural templates matching every supported locale', () {
      String applyNativeRule(Map<String, Object?> strings, int n) {
        final String lang = ((strings['locale'] as String?) ?? '')
            .split(RegExp('[_-]'))
            .first
            .toLowerCase();
        final String? one = strings['inDaysOne'] as String?;
        final String? few = strings['inDaysFew'] as String?;
        final String? other = strings['inDaysOther'] as String?;
        final String? template;
        if (<String>{'hr', 'bs', 'sr', 'ru', 'uk', 'be'}.contains(lang)) {
          final int mod10 = n % 10;
          final int mod100 = n % 100;
          if (mod10 == 1 && mod100 != 11) {
            template = one ?? other;
          } else if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
            template = few ?? other;
          } else {
            template = other;
          }
        } else {
          template = (n == 1 ? one : null) ?? other;
        }
        return template!.replaceAll('{n}', '$n');
      }

      const List<int> samples = <int>[
        2,
        3,
        4,
        5,
        11,
        12,
        14,
        21,
        22,
        24,
        25,
        101,
        111,
        121,
      ];
      for (final Locale locale in AppLocalizations.supportedLocales) {
        final AppLocalizations l10n = lookupAppLocalizations(locale);
        final Map<String, Object?> strings = _map(
          _build(WidgetInput(paired: true, now: _now), l10n)['strings'],
        );
        expect(strings['locale'], l10n.localeName);
        for (final int n in samples) {
          expect(
            applyNativeRule(strings, n),
            l10n.widgetWhenInDays(n),
            reason: '${locale.languageCode} for n=$n',
          );
        }
      }
    });

    test('no events leaves an empty list and the empty-state strings', () {
      final Map<String, Object?> s = _build(
        WidgetInput(paired: true, now: _now),
      );
      expect(s['events'], isEmpty);
      expect(_map(s['strings'])['noUpcoming'], 'No upcoming dates');
      expect(_map(s['strings'])['noUpcomingHint'], 'Plan something together.');
    });

    test('solo: the empty hint invites adding a date', () {
      final Map<String, Object?> s = _build(
        WidgetInput(paired: true, solo: true, now: _now),
      );
      expect(
        _map(s['strings'])['noUpcomingHint'],
        'Add a date to see it here.',
      );
    });

    test('Croatian text, plural and date', () {
      final Map<String, Object?> e = events(
        _build(
          WidgetInput(
            paired: true,
            now: _now,
            events: <WidgetEventInput>[
              _event('Rim', DateTime(2026, 11, 22), allDay: true),
            ],
          ),
          _hr,
        ),
      ).single;
      expect(e['when'], 'Za 5 dana');
      expect(e['time'], 'Cijeli dan');
      expect(e['date'], 'ned, 22 stu');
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
          list: (id: 'x', name: 'Secret', openItems: <String>['y']),
        ),
      );
      expect(s['paired'], false);
      expect(s['events'], isEmpty);
      expect(s['list'], isNull);
      expect(_map(s['strings'])['notPaired'], 'Not paired yet');
      expect(_map(s['strings'])['noLists'], 'No lists yet');
    });

    test('the encoded JSON holds no names or email', () {
      final String json = WidgetSnapshot.encode(
        WidgetInput(
          paired: true,
          now: _now,
          events: <WidgetEventInput>[_event('Dinner', _now)],
        ),
        _en,
      );
      expect(json, isNot(contains('@')));
      expect((jsonDecode(json) as Map<String, Object?>)['v'], 1);
    });
  });
}
