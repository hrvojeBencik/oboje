import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/notifications/notification_ids.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/prefs/budget_alert_prefs_store.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/finance/data/category_budget_watcher.dart';
import 'package:oboje_app/features/finance/domain/category_budget.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';

class _MockSessionCubit extends Mock implements SessionCubit {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchMonth extends Mock implements WatchMonthTransactionsUseCase {}

class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

Category _cat({
  String id = 'c1',
  String name = 'Groceries',
  int? budget,
  CategoryKind kind = CategoryKind.expense,
}) => Category(
  id: id,
  name: name,
  icon: 'cart',
  color: '#4A6B5D',
  kind: kind,
  monthlyBudgetMinor: budget,
);

Transaction _exp(
  String id,
  int amount,
  DateTime on, {
  String categoryId = 'c1',
}) => Transaction(
  id: id,
  amount: amount,
  type: TransactionType.expense,
  categoryId: categoryId,
  paidBy: Payer.user1,
  occurredOn: on,
  createdBy: 'u1',
  updatedAt: on,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  late _MockSessionCubit session;
  late StreamController<SessionState> sessionCtrl;
  late _MockWatchCategories watchCategories;
  late _MockWatchMonth watchMonth;
  late Map<int, StreamController<List<Transaction>>> monthCtrls;
  late StreamController<List<Category>> catCtrl;
  late CurrentPartnership current;
  late PlusAccess plus;
  late MemoryBudgetAlertPrefsStore prefs;
  late MemoryHintStore hints;
  late FakeNotificationGateway gateway;
  late LocaleCubit locale;
  late _MutableClock clock;
  late CategoryBudgetWatcher watcher;
  late List<({String type, Map<String, Object?>? props, num? value})> events;

  int monthKey(DateTime m) => m.year * 12 + m.month;

  Future<void> flush() async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  setUp(() {
    session = _MockSessionCubit();
    sessionCtrl = StreamController<SessionState>.broadcast();
    watchCategories = _MockWatchCategories();
    watchMonth = _MockWatchMonth();
    monthCtrls = <int, StreamController<List<Transaction>>>{};
    catCtrl = StreamController<List<Category>>.broadcast();
    clock = _MutableClock(DateTime(2026, 5, 15, 10));
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    plus = PlusAccess(current, clock, StoreEntitlement())..debugGrant = true;
    prefs = MemoryBudgetAlertPrefsStore(isEnabled: true);
    hints = MemoryHintStore();
    gateway = FakeNotificationGateway();
    locale = LocaleCubit(FakeLocaleStore());

    when(() => session.state).thenReturn(
      SessionState.ready(
        const AuthUser(id: 'u1', email: 'u1@example.com'),
        Partnership(
          id: 'p1',
          user1Id: 'u1',
          user2Id: 'u2',
          inviteCode: 'CODE12',
          inviteExpiresAt: DateTime.utc(2026, 12, 31),
          status: PartnershipStatus.active,
          currency: 'EUR',
        ),
      ),
    );
    when(() => session.stream).thenAnswer((_) => sessionCtrl.stream);
    when(() => watchCategories()).thenAnswer((_) => catCtrl.stream);
    when(() => watchMonth(any())).thenAnswer((Invocation inv) {
      final DateTime m = inv.positionalArguments.first as DateTime;
      return (monthCtrls[monthKey(m)] ??=
              StreamController<List<Transaction>>.broadcast())
          .stream;
    });

    watcher = CategoryBudgetWatcher(
      session,
      watchCategories,
      watchMonth,
      current,
      plus,
      prefs,
      hints,
      gateway,
      locale,
      clock,
    );

    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await watcher.stop();
    await sessionCtrl.close();
    await catCtrl.close();
    for (final StreamController<List<Transaction>> c in monthCtrls.values) {
      await c.close();
    }
    await locale.close();
  });

  test('alerts at 80% then 100%, once per month per device, never requests '
      'permission', () async {
    watcher.start();
    await flush();
    final StreamController<List<Transaction>> may =
        monthCtrls[monthKey(DateTime(2026, 5))]!;

    // Initial seed: budget €100, spend €0.
    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may.add(const <Transaction>[]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Reach 80% (€80).
    may.add(<Transaction>[_exp('t1', 8000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));
    expect(gateway.shown.single.body, contains('80%'));
    expect(gateway.shown.single.payload, 'oboje://expenses');
    expect(
      gateway.shown.single.id,
      budgetAlertNotificationId(
        categoryBudgetAlertKey('c1', DateTime(2026, 5), 80),
      ),
    );

    // Spend more (90%): must not duplicate 80%.
    may.add(<Transaction>[
      _exp('t1', 8000, DateTime(2026, 5, 10)),
      _exp('t2', 1000, DateTime(2026, 5, 11)),
    ]);
    await flush();
    expect(gateway.shown, hasLength(1));

    // Reach 100% (€100).
    may.add(<Transaction>[
      _exp('t1', 8000, DateTime(2026, 5, 10)),
      _exp('t2', 2000, DateTime(2026, 5, 11)),
    ]);
    await flush();
    expect(gateway.shown, hasLength(2));
    expect(gateway.shown.last.body, contains('100%'));

    // Further spending does not re-alert.
    may.add(<Transaction>[
      _exp('t1', 8000, DateTime(2026, 5, 10)),
      _exp('t2', 4000, DateTime(2026, 5, 11)),
    ]);
    await flush();
    expect(gateway.shown, hasLength(2));
    expect(gateway.requestPermissionCallCount, 0);

    expect(
      events.map((e) => (e.type, e.props?['threshold'])).toList(),
      equals(<(String, Object?)>[
        (AnalyticsEvent.budgetCategoryAlert, 80),
        (AnalyticsEvent.budgetCategoryAlert, 100),
      ]),
    );
  });

  test(
    'crossing both 80% and 100% at once shows only 100% and claims 80%',
    () async {
      watcher.start();
      await flush();
      final StreamController<List<Transaction>> may =
          monthCtrls[monthKey(DateTime(2026, 5))]!;

      catCtrl.add(<Category>[_cat(budget: 10000)]);
      may.add(const <Transaction>[]);
      await flush();

      may.add(<Transaction>[_exp('t1', 12000, DateTime(2026, 5, 10))]);
      await flush();

      expect(gateway.shown, hasLength(1));
      expect(gateway.shown.single.body, contains('100%'));
      expect(
        await hints.isClaimed(
          categoryBudgetAlertKey('c1', DateTime(2026, 5), 80),
        ),
        isTrue,
      );
      expect(
        await hints.isClaimed(
          categoryBudgetAlertKey('c1', DateTime(2026, 5), 100),
        ),
        isTrue,
      );
    },
  );

  test('silently claims when user sets or lowers budget below spend', () async {
    watcher.start();
    await flush();
    final StreamController<List<Transaction>> may =
        monthCtrls[monthKey(DateTime(2026, 5))]!;

    // Already €120 spent, no budget yet.
    catCtrl.add(<Category>[_cat(budget: null)]);
    may.add(<Transaction>[_exp('t1', 12000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    // User sets budget to €100 (below spend) -> silent claim, no alert.
    catCtrl.add(<Category>[_cat(budget: 10000)]);
    await flush();
    expect(gateway.shown, isEmpty);
    expect(
      await hints.isClaimed(
        categoryBudgetAlertKey('c1', DateTime(2026, 5), 100),
      ),
      isTrue,
    );

    // Another category: budget €200, spend €90 (45%). Lowering to €100 (90%)
    // claims 80% silently; reaching €105 still alerts 100%!
    catCtrl.add(<Category>[
      _cat(budget: 10000),
      _cat(id: 'c2', name: 'Dining', budget: 20000),
    ]);
    may.add(<Transaction>[
      _exp('t1', 12000, DateTime(2026, 5, 10)),
      _exp('t2', 9000, DateTime(2026, 5, 10), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Lower Dining budget to €100 -> 90% silently claimed.
    catCtrl.add(<Category>[
      _cat(budget: 10000),
      _cat(id: 'c2', name: 'Dining', budget: 10000),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Now Dining spends €15 more -> hits 105% -> alerts 100%!
    may.add(<Transaction>[
      _exp('t1', 12000, DateTime(2026, 5, 10)),
      _exp('t2', 9000, DateTime(2026, 5, 10), categoryId: 'c2'),
      _exp('t3', 1500, DateTime(2026, 5, 12), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, hasLength(1));
    expect(gateway.shown.single.body, contains('Dining'));
    expect(gateway.shown.single.body, contains('100%'));
  });

  test('no alerts without Plus or when the device switch is off', () async {
    plus.debugGrant = false;
    watcher.start();
    await flush();
    final StreamController<List<Transaction>> may =
        monthCtrls[monthKey(DateTime(2026, 5))]!;

    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may.add(const <Transaction>[]);
    await flush();

    // Plus off -> no alert.
    may.add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Turn Plus on, but switch off -> still no alert.
    plus.debugGrant = true;
    prefs.isEnabled = false;
    may.add(<Transaction>[_exp('t1', 10500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('new month resets alerts', () async {
    watcher.start();
    await flush();
    final StreamController<List<Transaction>> may =
        monthCtrls[monthKey(DateTime(2026, 5))]!;

    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may.add(const <Transaction>[]);
    await flush();

    may.add(<Transaction>[_exp('t1', 8000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));

    // Roll over to June.
    clock.current = DateTime(2026, 6, 1, 9);
    watcher.refreshIfDateChanged();
    await flush();
    final StreamController<List<Transaction>> june =
        monthCtrls[monthKey(DateTime(2026, 6))]!;

    catCtrl.add(<Category>[_cat(budget: 10000)]);
    june.add(<Transaction>[_exp('t2', 8500, DateTime(2026, 6, 1))]);
    await flush();

    expect(gateway.shown, hasLength(2));
    expect(
      gateway.shown.last.id,
      budgetAlertNotificationId(
        categoryBudgetAlertKey('c1', DateTime(2026, 6), 80),
      ),
    );
  });

  test('sign-out detaches watcher and setAlertsEnabled tracks event and '
      'requests permission when turning on', () async {
    watcher.start();
    await flush();
    final StreamController<List<Transaction>> may =
        monthCtrls[monthKey(DateTime(2026, 5))]!;

    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may.add(const <Transaction>[]);
    await flush();

    sessionCtrl.add(const SessionState.signedOut());
    await flush();

    may.add(<Transaction>[_exp('t1', 9000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    await watcher.setAlertsEnabled(false);
    expect(await prefs.enabled(), isFalse);
    expect(gateway.requestPermissionCallCount, 0);

    await watcher.setAlertsEnabled(true);
    expect(await prefs.enabled(), isTrue);
    expect(gateway.requestPermissionCallCount, 1);

    expect(
      events.map((e) => (e.type, e.props?['on'])).toList(),
      equals(<(String, Object?)>[
        (AnalyticsEvent.budgetAlertsToggled, false),
        (AnalyticsEvent.budgetAlertsToggled, true),
      ]),
    );
  });
}
