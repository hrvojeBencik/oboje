import 'dart:async';
import 'dart:ui' show Locale;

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
import 'package:oboje_app/core/sync/initial_pull_signal.dart';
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

/// Reports "the first pull is done" unless a test says otherwise.
class _FakePullSignal implements InitialPullSignal {
  bool done = true;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  final List<String> watched = <String>[];

  void setDone(bool value) {
    done = value;
    _changes.add(value);
  }

  @override
  Stream<bool> watchDone(String partnershipId) async* {
    watched.add(partnershipId);
    yield done;
    yield* _changes.stream;
  }
}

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
  late _FakePullSignal pullSignal;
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
    pullSignal = _FakePullSignal();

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
      pullSignal,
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

  // ---------------------------------------------------------------------
  // More alert rules
  // ---------------------------------------------------------------------

  StreamController<List<Transaction>> may() =>
      monthCtrls[monthKey(DateTime(2026, 5))]!;

  Future<void> seed(List<Category> cats, List<Transaction> txs) async {
    watcher.start();
    await flush();
    catCtrl.add(cats);
    may().add(txs);
    await flush();
  }

  List<Object?> alertThresholds() => <Object?>[
    for (final e in events)
      if (e.type == AnalyticsEvent.budgetCategoryAlert) e.props?['threshold'],
  ];

  test('0 to 85 percent alerts 80 once, then 85 to 105 alerts 100 once, '
      'with the localized title and body', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);

    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    may().add(<Transaction>[
      _exp('t1', 8500, DateTime(2026, 5, 10)),
      _exp('t2', 100, DateTime(2026, 5, 11)),
    ]);
    await flush();
    expect(gateway.shown, hasLength(1));
    expect(gateway.shown.single.title, 'Budget alert');
    expect(
      gateway.shown.single.body,
      "Groceries: 80% of this month's budget used",
    );

    may().add(<Transaction>[
      _exp('t1', 8500, DateTime(2026, 5, 10)),
      _exp('t2', 2000, DateTime(2026, 5, 11)),
    ]);
    await flush();
    may().add(<Transaction>[
      _exp('t1', 8500, DateTime(2026, 5, 10)),
      _exp('t2', 2000, DateTime(2026, 5, 11)),
      _exp('t3', 900, DateTime(2026, 5, 12)),
    ]);
    await flush();

    expect(gateway.shown, hasLength(2));
    expect(gateway.shown.last.body, contains('100%'));
    expect(alertThresholds(), <Object?>[80, 100]);
  });

  test('exactly 80 and exactly 100 percent already count as crossed', () async {
    await seed(<Category>[
      _cat(budget: 10000),
      _cat(id: 'c2', name: 'Dining', budget: 5000),
    ], const <Transaction>[]);

    may().add(<Transaction>[
      _exp('t1', 8000, DateTime(2026, 5, 10)),
      _exp('t2', 5000, DateTime(2026, 5, 10), categoryId: 'c2'),
    ]);
    await flush();
    expect(alertThresholds(), unorderedEquals(<Object?>[80, 100]));
    expect(
      gateway.shown.map((ShownNotification n) => n.body),
      unorderedEquals(<String>[
        "Groceries: 80% of this month's budget used",
        "Dining: 100% of this month's budget reached",
      ]),
    );
  });

  test('79 percent shows nothing', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 7999, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('50 to 110 percent in one change shows only the 100 alert and claims '
      '80', () async {
    await seed(
      <Category>[_cat(budget: 10000)],
      <Transaction>[_exp('t1', 5000, DateTime(2026, 5, 10))],
    );
    expect(gateway.shown, isEmpty);

    may().add(<Transaction>[_exp('t1', 11000, DateTime(2026, 5, 10))]);
    await flush();

    expect(gateway.shown, hasLength(1));
    expect(gateway.shown.single.body, contains('100%'));
    expect(alertThresholds(), <Object?>[100]);
    // 80 was claimed, so falling and rising again does not alert it later.
    may().add(<Transaction>[_exp('t1', 5000, DateTime(2026, 5, 10))]);
    await flush();
    may().add(<Transaction>[_exp('t1', 9000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));
  });

  test(
    'nothing on the first emission, even when already over budget',
    () async {
      await seed(
        <Category>[
          _cat(budget: 10000),
          _cat(id: 'c2', name: 'Dining', budget: 10000),
        ],
        <Transaction>[
          _exp('t1', 12000, DateTime(2026, 5, 10)),
          _exp('t2', 8500, DateTime(2026, 5, 10), categoryId: 'c2'),
        ],
      );
      expect(gateway.shown, isEmpty);
      expect(
        events.where((e) => e.type == AnalyticsEvent.budgetCategoryAlert),
        isEmpty,
      );

      // Same state again: still nothing.
      may().add(<Transaction>[
        _exp('t1', 12500, DateTime(2026, 5, 10)),
        _exp('t2', 8500, DateTime(2026, 5, 10), categoryId: 'c2'),
      ]);
      await flush();
      expect(gateway.shown, isEmpty);

      // Dining was seeded at 85 percent: reaching 100 percent still alerts.
      may().add(<Transaction>[
        _exp('t1', 12500, DateTime(2026, 5, 10)),
        _exp('t2', 10000, DateTime(2026, 5, 10), categoryId: 'c2'),
      ]);
      await flush();
      expect(gateway.shown, hasLength(1));
      expect(gateway.shown.single.body, contains('Dining'));
    },
  );

  test('a newly set budget never alerts, whether spend is above or between '
      'the thresholds', () async {
    await seed(
      <Category>[
        _cat(budget: null),
        _cat(id: 'c2', name: 'Dining', budget: null),
      ],
      <Transaction>[
        _exp('t1', 9000, DateTime(2026, 5, 10)),
        _exp('t2', 12000, DateTime(2026, 5, 10), categoryId: 'c2'),
      ],
    );

    catCtrl.add(<Category>[
      _cat(budget: 10000), // 90 percent
      _cat(id: 'c2', name: 'Dining', budget: 10000), // 120 percent
    ]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Both thresholds are claimed: more spend in either category stays quiet
    // at the thresholds already crossed.
    may().add(<Transaction>[
      _exp('t1', 9500, DateTime(2026, 5, 10)),
      _exp('t2', 15000, DateTime(2026, 5, 10), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);

    // Groceries was set at 90 percent, so it can still alert 100.
    may().add(<Transaction>[
      _exp('t1', 10000, DateTime(2026, 5, 10)),
      _exp('t2', 15000, DateTime(2026, 5, 10), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, hasLength(1));
    expect(gateway.shown.single.body, contains('Groceries'));
    expect(gateway.shown.single.body, contains('100%'));
  });

  test('lowering a budget below the spend is silent on this and any '
      'later emission', () async {
    await seed(
      <Category>[_cat(budget: 20000)],
      <Transaction>[_exp('t1', 9000, DateTime(2026, 5, 10))],
    );
    catCtrl.add(<Category>[_cat(budget: 8000)]); // now 112 percent
    await flush();
    expect(gateway.shown, isEmpty);
    may().add(<Transaction>[_exp('t1', 9500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('raising the budget and crossing again in the same month does not '
      'repeat an alert', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);

    may().add(<Transaction>[_exp('t1', 10500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));

    catCtrl.add(<Category>[_cat(budget: 20000)]); // 52 percent
    await flush();
    may().add(<Transaction>[_exp('t1', 17000, DateTime(2026, 5, 10))]); // 85
    await flush();
    may().add(<Transaction>[_exp('t1', 21000, DateTime(2026, 5, 10))]); // 105
    await flush();
    expect(gateway.shown, hasLength(1));
    expect(alertThresholds(), <Object?>[100]);
  });

  test(
    'raising the budget does not stop the next unclaimed threshold',
    () async {
      await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
      may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
      await flush();
      expect(gateway.shown, hasLength(1)); // 80

      catCtrl.add(<Category>[_cat(budget: 12000)]);
      await flush();
      may().add(<Transaction>[_exp('t1', 12500, DateTime(2026, 5, 10))]);
      await flush();
      expect(alertThresholds(), <Object?>[80, 100]);
    },
  );

  test('a new month starts clean: both thresholds can alert again', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 11000, DateTime(2026, 5, 10))]);
    await flush();
    expect(alertThresholds(), <Object?>[100]);

    clock.current = DateTime(2026, 6, 2, 9);
    watcher.refreshIfDateChanged();
    await flush();
    final StreamController<List<Transaction>> june =
        monthCtrls[monthKey(DateTime(2026, 6))]!;
    catCtrl.add(<Category>[_cat(budget: 10000)]);
    june.add(const <Transaction>[]);
    await flush();
    june.add(<Transaction>[_exp('t2', 8200, DateTime(2026, 6, 2))]);
    await flush();
    june.add(<Transaction>[_exp('t2', 10200, DateTime(2026, 6, 2))]);
    await flush();
    expect(alertThresholds(), <Object?>[100, 80, 100]);
    expect(
      gateway.shown.map((ShownNotification n) => n.id).toSet(),
      hasLength(3),
    );

    // May spending no longer counts and May's stream is ignored.
    may().add(<Transaction>[_exp('t1', 99999, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(3));
  });

  test('only this month counts: other months, income and system categories '
      'do not trigger alerts', () async {
    await seed(<Category>[
      _cat(budget: 10000),
      _cat(id: 'inc', name: 'Salary', budget: 10000, kind: CategoryKind.income),
      const Category(
        id: 'sys',
        name: 'Settle up',
        icon: 'wallet',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
        monthlyBudgetMinor: 100,
      ),
      _cat(id: 'zero', name: 'Zero', budget: 0),
    ], const <Transaction>[]);

    may().add(<Transaction>[
      _exp('a', 50000, DateTime(2026, 4, 30)),
      _exp('b', 50000, DateTime(2026, 6, 1)),
      _exp('c', 50000, DateTime(2026, 5, 10), categoryId: 'inc'),
      _exp('d', 50000, DateTime(2026, 5, 10), categoryId: 'sys'),
      _exp('e', 50000, DateTime(2026, 5, 10), categoryId: 'zero'),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test(
    'two categories alert separately with their own notification ids',
    () async {
      await seed(<Category>[
        _cat(budget: 10000),
        _cat(id: 'c2', name: 'Dining', budget: 10000),
      ], const <Transaction>[]);
      may().add(<Transaction>[
        _exp('t1', 8100, DateTime(2026, 5, 10)),
        _exp('t2', 8200, DateTime(2026, 5, 10), categoryId: 'c2'),
      ]);
      await flush();
      expect(gateway.shown, hasLength(2));
      expect(
        gateway.shown.map((ShownNotification n) => n.id).toSet(),
        hasLength(2),
      );
      expect(
        gateway.shown.map((ShownNotification n) => n.body),
        containsAll(<Matcher>[contains('Groceries'), contains('Dining')]),
      );
    },
  );

  test('the notification id is stable and sits in the budget block', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    may().add(<Transaction>[_exp('t1', 10500, DateTime(2026, 5, 10))]);
    await flush();

    final int id80 = gateway.shown[0].id;
    final int id100 = gateway.shown[1].id;
    // FNV-1a of the claim key, so ids never change between app runs.
    expect(id80, 2130714152);
    expect(id100, 2130713979);
    for (final int id in <int>[id80, id100]) {
      expect(id, greaterThanOrEqualTo(budgetAlertNotificationIdBase));
      expect(id, lessThan(budgetAlertNotificationIdBase + 0x1000));
      expect(isEventReminderNotificationId(id), isFalse);
      expect(isWarrantyNotificationId(id), isFalse);
    }
    expect(
      gateway.shown.every((n) => n.payload == CategoryBudgetWatcher.payload),
      isTrue,
    );
  });

  test('budget.category_alert carries only the threshold', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    final alerts = events
        .where((e) => e.type == AnalyticsEvent.budgetCategoryAlert)
        .toList();
    expect(alerts, hasLength(1));
    expect(alerts.single.props, <String, Object?>{'threshold': 80});
  });

  test('thresholds crossed while Plus is off are claimed silently, so '
      'renewing Plus fires nothing stale; a later crossing still alerts', () async {
    plus.debugGrant = false;
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
    expect(
      events.where((e) => e.type == AnalyticsEvent.budgetCategoryAlert),
      isEmpty,
    );

    // Back on: 80 % was claimed while off, so the next change at 86 % is quiet.
    plus.debugGrant = true;
    may().add(<Transaction>[_exp('t1', 8600, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    // 100 % was not crossed while off, so it still alerts.
    may().add(<Transaction>[_exp('t1', 10500, DateTime(2026, 5, 10))]);
    await flush();
    expect(alertThresholds(), <Object?>[100]);
  });

  test('both thresholds crossed while Plus is off stay quiet after it is '
      'back on', () async {
    plus.debugGrant = false;
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 10500, DateTime(2026, 5, 10))]);
    await flush();

    plus.debugGrant = true;
    may().add(<Transaction>[_exp('t1', 10600, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('the device switch off shows nothing and claims what was crossed; '
      'turning it on later alerts only for a new threshold', () async {
    prefs.isEnabled = false;
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    await watcher.setAlertsEnabled(true);
    may().add(<Transaction>[_exp('t1', 8600, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    may().add(<Transaction>[_exp('t1', 10100, DateTime(2026, 5, 10))]);
    await flush();
    expect(alertThresholds(), <Object?>[100]);
  });

  test('nothing alerts while the first pull of the space is still running, '
      'even for budgets already over 80 and 100 percent', () async {
    pullSignal.done = false;
    watcher.start();
    await flush();
    // A fresh sign-in: empty first emission, then categories, then the rows
    // arrive one by one.
    catCtrl.add(const <Category>[]);
    may().add(const <Transaction>[]);
    await flush();
    catCtrl.add(<Category>[
      _cat(budget: 10000),
      _cat(id: 'c2', name: 'Dining', budget: 5000),
    ]);
    await flush();
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    may().add(<Transaction>[
      _exp('t1', 8500, DateTime(2026, 5, 10)),
      _exp('t2', 6000, DateTime(2026, 5, 11), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);

    // The pull finishes; what was claimed stays quiet, a real change alerts.
    pullSignal.setDone(true);
    await flush();
    may().add(<Transaction>[
      _exp('t1', 8700, DateTime(2026, 5, 10)),
      _exp('t2', 6000, DateTime(2026, 5, 11), categoryId: 'c2'),
    ]);
    await flush();
    expect(gateway.shown, isEmpty);
    may().add(<Transaction>[
      _exp('t1', 10200, DateTime(2026, 5, 10)),
      _exp('t2', 6000, DateTime(2026, 5, 11), categoryId: 'c2'),
    ]);
    await flush();
    expect(alertThresholds(), <Object?>[100]);
  });

  test('a changed partnership re-seeds silently and waits for its own '
      'first pull', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    expect(pullSignal.watched, <String>['p1']);

    // Joined a partner: another space, whose pull has not finished.
    pullSignal.done = false;
    current.set(
      partnershipId: 'p2',
      userId: 'u1',
      partnerId: 'u3',
      currency: 'EUR',
      user1Id: 'u1',
    );
    sessionCtrl.add(
      SessionState.ready(
        const AuthUser(id: 'u1', email: 'u1@example.com'),
        Partnership(
          id: 'p2',
          user1Id: 'u1',
          user2Id: 'u3',
          inviteCode: 'CODE12',
          inviteExpiresAt: DateTime.utc(2026, 12, 31),
          status: PartnershipStatus.active,
          currency: 'EUR',
        ),
      ),
    );
    await flush();
    expect(pullSignal.watched, <String>['p1', 'p2']);

    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may().add(<Transaction>[_exp('t9', 9500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('signing out while an attach is in flight does not throw or '
      'subscribe', () async {
    // Like the real use case: needs a partnership.
    when(() => watchCategories()).thenAnswer((_) {
      current.requirePartnershipId();
      return catCtrl.stream;
    });
    watcher.start();
    await flush();
    sessionCtrl.add(const SessionState.signedOut());
    await flush();
    expect(catCtrl.hasListener, isFalse);

    sessionCtrl.add(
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
    // The session ends (and clears the partnership) before the attach has
    // got past its first await.
    current.clear();
    await flush();
    expect(catCtrl.hasListener, isFalse);
  });

  test('rapid session emissions subscribe to the data once', () async {
    watcher.start();
    for (int i = 0; i < 4; i++) {
      sessionCtrl.add(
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
    }
    await flush();
    expect(pullSignal.watched, <String>['p1']);
    verify(() => watchCategories()).called(1);
  });

  test('sign-out stops alerts and signing in again does not alert for what '
      'happened meanwhile', () async {
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    sessionCtrl.add(const SessionState.signedOut());
    await flush();
    may().add(<Transaction>[_exp('t1', 9000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);

    sessionCtrl.add(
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
    await flush();
    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may().add(<Transaction>[_exp('t1', 9000, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, isEmpty);
  });

  test('start twice and stop twice are harmless', () async {
    watcher.start();
    watcher.start();
    await flush();
    catCtrl.add(<Category>[_cat(budget: 10000)]);
    may().add(const <Transaction>[]);
    await flush();
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));
    await watcher.stop();
    await watcher.stop();
    may().add(<Transaction>[_exp('t1', 11500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown, hasLength(1));
  });

  test('alert text is localized to the app language', () async {
    await locale.select(const Locale('hr'));
    await seed(<Category>[_cat(budget: 10000)], const <Transaction>[]);
    may().add(<Transaction>[_exp('t1', 8500, DateTime(2026, 5, 10))]);
    await flush();
    expect(gateway.shown.single.title, 'Upozorenje za budžet');
    expect(
      gateway.shown.single.body,
      'Groceries: iskorišteno 80 % mjesečnog budžeta',
    );
  });
}
