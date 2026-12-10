import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/session/last_used_list.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import 'package:oboje_app/core/db/converters.dart'
    show PartnershipStatus, RepeatRule;
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_items_use_case.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/features/widgets/data/home_widget_sync_service.dart';
import 'package:oboje_app/features/widgets/data/home_widget_writer.dart';
import 'package:oboje_app/features/widgets/domain/widget_snapshot.dart';

class _MockSession extends MockCubit<SessionState> implements SessionCubit {}

class _MockUpcoming extends Mock implements WatchUpcomingEventsUseCase {}

class _MockLists extends Mock implements WatchListsUseCase {}

class _MockItems extends Mock implements WatchItemsUseCase {}

const MethodChannel _channel = MethodChannel('home_widget');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());

  late List<MethodCall> calls;
  late _MockSession session;
  late StreamController<SessionState> states;
  late AppDatabase db;
  late HomeWidgetSyncService service;
  late _MockUpcoming upcoming;
  late _MockLists lists;
  late CurrentPartnership current;
  late PlusAccess plus;
  late _MutableClock clock;
  late MemoryHintStore hints;

  setUp(() {
    calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
          calls.add(call);
          return true;
        });
    session = _MockSession();
    states = StreamController<SessionState>.broadcast();
    whenListen(
      session,
      states.stream,
      initialState: const SessionState.loading(),
    );
    db = AppDatabase.forTesting();
    upcoming = _MockUpcoming();
    lists = _MockLists();
    clock = _MutableClock(DateTime(2026, 11, 17, 10));
    current = CurrentPartnership();
    plus = PlusAccess(
      current,
      FixedClock(DateTime(2026, 11, 17, 10)),
      StoreEntitlement(),
    );
    hints = MemoryHintStore();
    service = HomeWidgetSyncService(
      session,
      HomeWidgetWriter(debounce: const Duration(milliseconds: 10)),
      upcoming,
      lists,
      _MockItems(),
      LastUsedList(),
      current,
      LocaleCubit(FakeLocaleStore()),
      clock,
      plus,
      hints,
    );
  });

  tearDown(() async {
    await service.stop();
    await states.close();
    await db.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  List<MethodCall> saves() =>
      calls.where((MethodCall c) => c.method == 'saveWidgetData').toList();

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 80));

  test('loading leaves the widgets untouched', () async {
    service.start();
    await settle();
    expect(saves(), isEmpty);
  });

  test('sign-out clears the snapshot', () async {
    service.start();
    states.add(const SessionState.signedOut());
    await settle();

    expect(saves(), hasLength(1));
    expect(saves().single.arguments['id'], WidgetSnapshot.storageKey);
    expect(saves().single.arguments['data'], isNull);
    expect(
      calls.where((MethodCall c) => c.method == 'updateWidget'),
      hasLength(widgetTargets.length),
    );
  });

  test('losing the space writes the "not paired" snapshot', () async {
    service.start();
    states.add(
      const SessionState.settingUp(AuthUser(id: 'u1', email: 'a@b.c')),
    );
    await settle();

    expect(saves(), hasLength(1));
    final Map<String, Object?> json = jsonDecode(
      saves().single.arguments['data'] as String,
    ) as Map<String, Object?>;
    expect(json['paired'], false);
    expect(json['events'], isEmpty);
    expect(json.toString(), isNot(contains('a@b.c')));
  });

  Event event(
    String id,
    DateTime startsAt, {
    DateTime? endsAt,
    bool allDay = false,
    RepeatRule repeat = RepeatRule.never,
    String? location,
    bool isPersonal = false,
    String createdBy = 'u1',
  }) => Event(
    id: id,
    title: 'Title $id',
    startsAt: startsAt,
    endsAt: endsAt,
    allDay: allDay,
    location: location,
    repeatRule: repeat,
    isPersonal: isPersonal,
    createdBy: createdBy,
    updatedAt: DateTime(2026, 11),
  );

  void pair() {
    when(() => lists())
        .thenAnswer((_) => Stream<List<ShoppingList>>.value(const []));
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    plus.debugGrant = true;
    service.start();
    states.add(SessionState.ready(_user, _partnership));
  }

  Map<String, Object?> lastSnapshot() =>
      jsonDecode(saves().last.arguments['data'] as String)
          as Map<String, Object?>;

  List<String> shownIds() => <String>[
    for (final Object? e in lastSnapshot()['events']! as List<Object?>)
      (e! as Map<String, Object?>)['id']! as String,
  ];

  test('a paired snapshot waits for the events and lists, then carries the '
      'next occurrences soonest first', () async {
    final StreamController<List<Event>> events =
        StreamController<List<Event>>.broadcast();
    addTearDown(events.close);
    when(() => upcoming(any())).thenAnswer((_) => events.stream);
    pair();
    await settle();
    expect(saves(), isEmpty, reason: 'the events have not arrived');

    events.add(<Event>[
      event('late', DateTime(2026, 12, 24, 20)),
      event('past', DateTime(2026, 11, 1, 9)),
      event('soon', DateTime(2026, 11, 18, 19), location: 'Nonna'),
    ]);
    await settle();

    expect(saves(), hasLength(1));
    expect(lastSnapshot()['paired'], true);
    expect(shownIds(), <String>['soon', 'late']);
    final Map<String, Object?> first =
        (lastSnapshot()['events']! as List<Object?>).first!
            as Map<String, Object?>;
    expect(first['location'], 'Nonna');
    expect(first['when'], 'Tomorrow');
  });

  test('the empty hint turns solo-aware, and refreshes when a partner '
      'joins', () async {
    when(() => upcoming(any()))
        .thenAnswer((_) => Stream<List<Event>>.value(const <Event>[]));
    pair();
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: null,
      currency: 'EUR',
      user1Id: 'u1',
    );
    await settle();
    Map<String, Object?> strings() =>
        lastSnapshot()['strings']! as Map<String, Object?>;
    expect(strings()['noUpcomingHint'], 'Add a date to see it here.');

    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    await settle();
    expect(strings()['noUpcomingHint'], 'Plan something together.');
  });

  test('a repeating event expands into upcoming occurrences, not just one', () async {
    when(() => upcoming(any())).thenAnswer(
      (_) => Stream<List<Event>>.value(<Event>[
        event('weekly', DateTime(2026, 10, 1, 18), repeat: RepeatRule.weekly),
      ]),
    );
    pair();
    await settle();

    final List<Map<String, Object?>> evs = <Map<String, Object?>>[
      for (final Object? e in lastSnapshot()['events']! as List<Object?>)
        e! as Map<String, Object?>,
    ];
    expect(evs, hasLength(widgetMaxEvents));
    // 1 Oct 2026 is a Thursday, so after Tue 17 Nov we get 19 Nov, 26 Nov, ...
    expect(evs[0]['day'], '2026-11-19');
    expect(evs[1]['day'], '2026-11-26');
    expect(evs[2]['day'], '2026-12-03');
  });

  test(
    'expanded repeating occurrences interleave chronologically with one-offs',
    () async {
      when(() => upcoming(any())).thenAnswer(
        (_) => Stream<List<Event>>.value(<Event>[
          event('daily', DateTime(2026, 11, 1, 8), repeat: RepeatRule.daily),
          event('dinner', DateTime(2026, 11, 18, 19)),
        ]),
      );
      pair();
      await settle();

      final List<Map<String, Object?>> evs = <Map<String, Object?>>[
        for (final Object? e in lastSnapshot()['events']! as List<Object?>)
          e! as Map<String, Object?>,
      ];
      expect(evs, hasLength(widgetMaxEvents));
      // clock is Nov 17 10:00 -> daily 08:00 starts tomorrow (Nov 18 08:00),
      // followed by dinner on Nov 18 19:00, then daily Nov 19, 20, ...
      expect(evs[0]['id'], 'daily');
      expect(evs[0]['day'], '2026-11-18');
      expect(evs[1]['id'], 'dinner');
      expect(evs[1]['day'], '2026-11-18');
      expect(evs[2]['id'], 'daily');
      expect(evs[2]['day'], '2026-11-19');
    },
  );

  test('a changed event rewrites the snapshot', () async {
    final StreamController<List<Event>> events =
        StreamController<List<Event>>.broadcast();
    addTearDown(events.close);
    when(() => upcoming(any())).thenAnswer((_) => events.stream);
    pair();
    await settle();
    events.add(<Event>[event('a', DateTime(2026, 11, 20, 9))]);
    await settle();
    events.add(<Event>[event('b', DateTime(2026, 11, 19, 9))]);
    await settle();

    expect(saves(), hasLength(2));
    expect(shownIds(), <String>['b']);
  });

  test('carries up to 8 upcoming events, marks personal ones without user '
      'ids, and keeps today all-day events visible', () async {
    when(() => upcoming(any())).thenAnswer(
      (_) => Stream<List<Event>>.value(<Event>[
        event('today-allday', DateTime(2026, 11, 17), allDay: true),
        event('today-personal', DateTime(2026, 11, 17, 18), isPersonal: true),
        for (int i = 1; i <= 8; i++)
          event('future-$i', DateTime(2026, 11, 17 + i, 12)),
      ]),
    );
    pair();
    await settle();

    final List<Map<String, Object?>> evs = <Map<String, Object?>>[
      for (final Object? e in lastSnapshot()['events']! as List<Object?>)
        e! as Map<String, Object?>,
    ];
    expect(evs, hasLength(widgetMaxEvents));
    expect(evs[0]['id'], 'today-allday');
    expect(evs[0]['allDay'], true);
    expect(evs[0]['personal'], false);
    expect(evs[1]['id'], 'today-personal');
    expect(evs[1]['personal'], true);
    expect(
      lastSnapshot().toString(),
      isNot(contains('u1')),
      reason: 'user ids must never leak into the widget snapshot',
    );
    final List<String> refreshedIos = calls
        .where((MethodCall c) => c.method == 'updateWidget')
        .map((MethodCall c) => c.arguments['ios'] as String)
        .toList();
    expect(refreshedIos, contains('ObojeUpcomingWidget'));
    expect(refreshedIos, contains('ObojeNextDateWidget'));
  });

  test('a timed event over several days keeps its real last day', () async {
    when(() => upcoming(any())).thenAnswer(
      (_) => Stream<List<Event>>.value(<Event>[
        event(
          'trip',
          DateTime(2026, 11, 18, 18),
          endsAt: DateTime(2026, 11, 20, 10),
        ),
        event(
          'party',
          DateTime(2026, 11, 21, 20),
          endsAt: DateTime(2026, 11, 22),
        ),
      ]),
    );
    pair();
    await settle();

    final List<Object?> shown = lastSnapshot()['events']! as List<Object?>;
    expect((shown[0]! as Map<String, Object?>)['endDay'], '2026-11-20');
    // Ends at midnight: the next day is not part of it.
    expect((shown[1]! as Map<String, Object?>)['endDay'], isNull);
  });

  test('a timed event over several days stays until it ends', () async {
    when(() => upcoming(any())).thenAnswer(
      (_) => Stream<List<Event>>.value(<Event>[
        event(
          'trip',
          DateTime(2026, 11, 16, 18),
          endsAt: DateTime(2026, 11, 18, 10),
        ),
        event(
          'over',
          DateTime(2026, 11, 15, 18),
          endsAt: DateTime(2026, 11, 17, 9),
        ),
        event(
          'meeting',
          DateTime(2026, 11, 17, 9),
          endsAt: DateTime(2026, 11, 17, 11),
        ),
      ]),
    );
    pair();
    await settle();

    expect(shownIds(), <String>['trip']);
  });

  test(
    'ongoing multi-day all-day event stays in the widget snapshot with endDay',
    () async {
      // clock is 2026-11-17 10:00; trip started yesterday and runs through Nov 20.
      when(() => upcoming(any())).thenAnswer(
        (_) => Stream<List<Event>>.value(<Event>[
          event(
            'trip',
            DateTime(2026, 11, 16),
            endsAt: DateTime(2026, 11, 20),
            allDay: true,
          ),
        ]),
      );
      pair();
      await settle();

      final Map<String, Object?> e =
          (lastSnapshot()['events']! as List<Object?>).single!
              as Map<String, Object?>;
      expect(e['id'], 'trip');
      expect(e['day'], '2026-11-16');
      expect(e['endDay'], '2026-11-20');
      expect(e['when'], 'Today');
    },
  );

  test('excludes partner personal events from widgets while keeping mine and shared', () async {
    when(() => upcoming(any())).thenAnswer(
      (_) => Stream<List<Event>>.value(<Event>[
        event(
          'partner-personal',
          DateTime(2026, 11, 18, 9),
          isPersonal: true,
          createdBy: 'u2',
        ),
        event(
          'my-personal',
          DateTime(2026, 11, 18, 12),
          isPersonal: true,
          createdBy: 'u1',
        ),
        event(
          'shared-by-partner',
          DateTime(2026, 11, 18, 19),
          isPersonal: false,
          createdBy: 'u2',
        ),
      ]),
    );
    pair();
    await settle();

    expect(shownIds(), <String>['my-personal', 'shared-by-partner']);
    final List<Map<String, Object?>> evs = <Map<String, Object?>>[
      for (final Object? e in lastSnapshot()['events']! as List<Object?>)
        e! as Map<String, Object?>,
    ];
    expect(evs[0]['personal'], true);
    expect(evs[1]['personal'], false);
  });

  group('widgets.installed analytics', () {
    late List<AnalyticsRecord> records;

    setUp(() {
      records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
    });

    tearDown(() {
      Analytics.debugRecorder = null;
    });

    test(
      'reports iOS installed widget counts at most once per calendar day',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (MethodCall call) async {
              calls.add(call);
              if (call.method == 'getInstalledWidgets') {
                return <Map<String, Object?>>[
                  <String, Object?>{'kind': 'ObojeNextDateWidget'},
                  <String, Object?>{'kind': 'ObojeShoppingWidget'},
                  <String, Object?>{'kind': 'ObojeShoppingWidget'},
                ];
              }
              return true;
            });

        final StreamController<List<Event>> events =
            StreamController<List<Event>>.broadcast();
        addTearDown(events.close);
        when(() => upcoming(any())).thenAnswer((_) => events.stream);
        pair();
        await settle();
        events.add(<Event>[event('a', DateTime(2026, 11, 18, 10))]);
        await settle();

        expect(records, hasLength(1));
        expect(records.single.type, AnalyticsEvent.widgetsInstalled);
        expect(records.single.props, <String, Object?>{
          'shopping': 2,
          'nextDate': 1,
          'upcoming': 0,
          'quickExpense': 0,
          'total': 3,
        });
        expect(await hints.isClaimed('widgets_installed_2026-11-17'), isTrue);

        // Second snapshot on the same day does not report again.
        events.add(<Event>[event('b', DateTime(2026, 11, 19, 10))]);
        await settle();
        expect(records, hasLength(1));

        // Next calendar day reports again.
        clock.value = DateTime(2026, 11, 18, 9);
        events.add(<Event>[event('c', DateTime(2026, 11, 20, 10))]);
        await settle();
        expect(records, hasLength(2));
        expect(await hints.isClaimed('widgets_installed_2026-11-18'), isTrue);
      },
    );

    test('maps Android short and qualified provider class names', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (MethodCall call) async {
            calls.add(call);
            if (call.method == 'getInstalledWidgets') {
              return <Map<String, Object?>>[
                <String, Object?>{
                  'widgetId': 1,
                  'androidClassName': '.UpcomingWidgetProvider',
                },
                <String, Object?>{
                  'widgetId': 2,
                  'androidClassName':
                      'dev.hrvojebencik.oboje.QuickExpenseWidgetProvider',
                },
              ];
            }
            return true;
          });

      when(() => upcoming(any()))
          .thenAnswer((_) => Stream<List<Event>>.value(const <Event>[]));
      pair();
      await settle();

      expect(records, hasLength(1));
      expect(records.single.type, AnalyticsEvent.widgetsInstalled);
      expect(records.single.props, <String, Object?>{
        'shopping': 0,
        'nextDate': 0,
        'upcoming': 1,
        'quickExpense': 1,
        'total': 2,
      });
    });

    test(
      'skips silently when getInstalledWidgets throws or is unsupported',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(_channel, (MethodCall call) async {
              calls.add(call);
              if (call.method == 'getInstalledWidgets') {
                throw MissingPluginException('unsupported');
              }
              return true;
            });

        when(() => upcoming(any()))
            .thenAnswer((_) => Stream<List<Event>>.value(const <Event>[]));
        pair();
        await settle();

        expect(records, isEmpty);
        expect(await hints.isClaimed('widgets_installed_2026-11-17'), isFalse);
      },
    );
  });
}

const AuthUser _user = AuthUser(id: 'u1', email: 'a@b.c');
final Partnership _partnership = Partnership(
  id: 'p1',
  user1Id: 'u1',
  user2Id: 'u2',
  inviteCode: 'ABC123',
  inviteExpiresAt: DateTime(2026, 11, 18),
  status: PartnershipStatus.active,
  currency: 'EUR',
);

class _MutableClock implements Clock {
  _MutableClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}
