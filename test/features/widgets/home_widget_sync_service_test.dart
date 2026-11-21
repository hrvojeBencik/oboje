import 'dart:async';
import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/session/last_used_list.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_summary_use_case.dart';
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

class _MockSummary extends Mock implements WatchMonthSummaryUseCase {}

class _MockUpcoming extends Mock implements WatchUpcomingEventsUseCase {}

class _MockLists extends Mock implements WatchListsUseCase {}

class _MockItems extends Mock implements WatchItemsUseCase {}

const MethodChannel _channel = MethodChannel('home_widget');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late _MockSession session;
  late StreamController<SessionState> states;
  late AppDatabase db;
  late HomeWidgetSyncService service;
  late _MockSummary summary;
  late _MockUpcoming upcoming;
  late _MockLists lists;
  late CurrentPartnership current;
  late PlusAccess plus;
  late _MutableClock clock;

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
    summary = _MockSummary();
    upcoming = _MockUpcoming();
    lists = _MockLists();
    clock = _MutableClock(DateTime(2026, 11, 17, 10));
    current = CurrentPartnership();
    plus = PlusAccess(
      current,
      FixedClock(DateTime(2026, 11, 17, 10)),
      StoreEntitlement(),
    );
    service = HomeWidgetSyncService(
      session,
      HomeWidgetWriter(debounce: const Duration(milliseconds: 10)),
      summary,
      upcoming,
      lists,
      _MockItems(),
      LastUsedList(),
      current,
      LocaleCubit(FakeLocaleStore()),
      clock,
      plus,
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

  test('losing the partnership writes the "not paired" snapshot', () async {
    service.start();
    states.add(
      const SessionState.needsPartner(AuthUser(id: 'u1', email: 'a@b.c'), null),
    );
    await settle();

    expect(saves(), hasLength(1));
    final Map<String, Object?> json = jsonDecode(
      saves().single.arguments['data'] as String,
    ) as Map<String, Object?>;
    expect(json['paired'], false);
    expect(json['spend'], isNull);
    expect(json.toString(), isNot(contains('a@b.c')));
  });

  test('a paired snapshot waits for the month summary, events and lists, '
      'then shows this month\'s spend', () async {
    final StreamController<MonthSummary> summaries =
        StreamController<MonthSummary>.broadcast();
    addTearDown(summaries.close);
    when(() => summary(any())).thenAnswer((_) => summaries.stream);
    when(() => upcoming(any()))
        .thenAnswer((_) => Stream<List<Event>>.value(const <Event>[]));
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
    await settle();
    expect(saves(), isEmpty, reason: 'the month summary has not arrived');

    summaries.add(
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 124050,
        income: 0,
        expenseCount: 4,
      ),
    );
    await settle();

    verify(() => summary(DateTime(2026, 11))).called(1);
    expect(saves(), hasLength(1));
    final Map<String, Object?> json = jsonDecode(
      saves().single.arguments['data'] as String,
    ) as Map<String, Object?>;
    expect(json['paired'], true);
    expect(
      (json['spend']! as Map<String, Object?>)['text'],
      '€1.240,50 spent together in November',
    );
    expect(json.containsKey('balance'), isFalse);
  });

  test('coming back in a new month follows it: the December summary is '
      'watched and nothing is written until it arrives', () async {
    final StreamController<MonthSummary> november =
        StreamController<MonthSummary>.broadcast();
    final StreamController<MonthSummary> december =
        StreamController<MonthSummary>.broadcast();
    addTearDown(november.close);
    addTearDown(december.close);
    when(() => summary(DateTime(2026, 11)))
        .thenAnswer((_) => november.stream);
    when(() => summary(DateTime(2026, 12)))
        .thenAnswer((_) => december.stream);
    when(() => upcoming(any()))
        .thenAnswer((_) => Stream<List<Event>>.value(const <Event>[]));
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
    await settle();
    november.add(
      MonthSummary(
        month: DateTime(2026, 11),
        spend: 5000,
        income: 0,
        expenseCount: 1,
      ),
    );
    await settle();
    expect(saves(), hasLength(1));

    clock.value = DateTime(2026, 12, 1, 9);
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await settle();
    verify(() => summary(DateTime(2026, 12))).called(1);
    expect(saves(), hasLength(1), reason: 'December has not arrived yet');

    december.add(
      MonthSummary(
        month: DateTime(2026, 12),
        spend: 1200,
        income: 0,
        expenseCount: 1,
      ),
    );
    await settle();
    final Map<String, Object?> json = jsonDecode(
      saves().last.arguments['data'] as String,
    ) as Map<String, Object?>;
    expect(
      (json['spend']! as Map<String, Object?>)['text'],
      '€12,00 spent together in December',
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
