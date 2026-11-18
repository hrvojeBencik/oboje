import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/prefs/hint_store.dart';
import 'package:twogether_app/core/router/app_router.dart';
import 'package:twogether_app/core/sync/fake_remote_store.dart';
import 'package:twogether_app/core/sync/remote_store.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/test_services.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/finance/data/mappers/finance_mappers.dart';
import 'package:twogether_app/features/finance/domain/balance.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_state.dart';
import 'package:twogether_app/features/store_demo/store_demo.dart';
import 'package:twogether_app/features/store_demo/store_demo_app.dart';
import 'package:twogether_app/features/store_demo/store_demo_di.dart';
import 'package:twogether_app/features/store_demo/store_demo_ids.dart';
import 'package:twogether_app/features/store_demo/store_demo_screen.dart';
import 'package:twogether_app/features/store_demo/store_demo_seeder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('StoreDemoSeeder', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.forTesting());
    tearDown(() => db.close());

    Future<void> seed(DateTime now, String lang) =>
        StoreDemoSeeder(db).seed(now: now, languageCode: lang);

    test('writes the expected number of rows per table', () async {
      await seed(DateTime(2026, 11, 18, 14, 30), 'en');

      expect((await db.select(db.profiles).get()), hasLength(2));
      expect((await db.select(db.partnerships).get()), hasLength(1));
      expect((await db.select(db.lists).get()), hasLength(3));
      expect((await db.select(db.listItems).get()), hasLength(22));
      expect((await db.select(db.categories).get()), hasLength(6));
      expect((await db.select(db.funds).get()), hasLength(2));
      expect((await db.select(db.events).get()), hasLength(4));
      // 12 expenses this month, 9 last month, 1 settlement, 8 deposits.
      expect((await db.select(db.transactions).get()), hasLength(30));
    });

    test('Groceries: 9 items, 3 ticked by Luka, some with prices', () async {
      await seed(DateTime(2026, 11, 18, 14, 30), 'en');
      final List<ListItemRow> items = await db.listsDao.getItems(
        StoreDemoIds.groceriesList,
      );
      expect(items, hasLength(9));
      final Iterable<ListItemRow> ticked = items.where((i) => i.isChecked);
      expect(ticked, hasLength(3));
      expect(ticked.every((i) => i.checkedBy == StoreDemoIds.luka), isTrue);
      expect(items.where((i) => i.estimatedCost != null), isNotEmpty);
    });

    test('Renovation has a 4.000 budget; Rome has 6 items', () async {
      await seed(DateTime(2026, 11, 18, 14, 30), 'en');
      final ListRow reno = (await db.listsDao.getList(
        StoreDemoIds.renovationList,
      ))!;
      expect(reno.type, ListType.complex);
      expect(reno.budgetMinor, 400000);
      expect(await db.listsDao.getItems(StoreDemoIds.romeList), hasLength(6));
    });

    test('names are English or Croatian by language', () async {
      await seed(DateTime(2026, 11, 18), 'en');
      expect(
        (await db.listsDao.getList(StoreDemoIds.groceriesList))!.name,
        'Groceries',
      );
      expect(
        (await db.financeDao.getFund(StoreDemoIds.romeFund))!.name,
        'Rome trip',
      );
      await db.clearAll();
      await seed(DateTime(2026, 11, 18), 'hr');
      expect(
        (await db.listsDao.getList(StoreDemoIds.groceriesList))!.name,
        'Namirnice',
      );
      expect(
        (await db.listsDao.getList(StoreDemoIds.renovationList))!.name,
        'Uređenje doma',
      );
      expect(
        (await db.financeDao.getCategory(StoreDemoIds.catEatingOut))!.name,
        'Restorani',
      );
    });

    for (final DateTime now in <DateTime>[
      DateTime(2026, 11, 18, 14, 30),
      DateTime(2026, 12, 1, 8, 0),
      DateTime(2027, 1, 31, 23, 0),
    ]) {
      test('balance is Luka owes Ana 42,80 on $now', () async {
        await seed(now, 'en');
        final List<TransactionRow> rows = await db
            .select(db.transactions)
            .get();
        final RunningBalance balance = computeRunningBalance(
          rows.map((TransactionRow r) => r.toEntity()),
          isUser1: true,
        );
        expect(balance.amount, 4280);
        // Nothing is dated in the future, and the settlement is last month.
        expect(rows.every((r) => !r.occurredOn.isAfter(now)), isTrue);
        final TransactionRow settle = rows.singleWhere(
          (r) => r.type == TransactionType.settlement,
        );
        expect(
          settle.occurredOn.month,
          DateTime(now.year, now.month - 1).month,
        );
      });
    }

    test('dates are relative to today', () async {
      final DateTime now = DateTime(2026, 11, 18, 14, 30);
      await seed(now, 'en');
      final EventRow dinner = (await db.eventsDao.getEvent(
        'demo-event-dinner',
      ))!;
      expect(dinner.startsAt, DateTime(2026, 11, 20, 19));
      expect(dinner.endsAt, DateTime(2026, 11, 20, 21));
      final EventRow rome = (await db.eventsDao.getEvent('demo-event-rome'))!;
      expect(rome.allDay, isTrue);
      expect(rome.isPinned, isTrue);
      expect(rome.startsAt, DateTime(2026, 11, 18 + 42));
      expect(rome.endsAt!.difference(rome.startsAt).inDays, 3);
      expect(
        (await db.eventsDao.getEvent('demo-event-anniversary'))!.repeatRule,
        RepeatRule.yearly,
      );
      expect(
        (await db.eventsDao.getEvent('demo-event-gym'))!.repeatRule,
        RepeatRule.weekly,
      );

      final FundRow fund = (await db.financeDao.getFund(
        StoreDemoIds.romeFund,
      ))!;
      expect(fund.targetAmount, 150000);
      expect(fund.deadline, DateTime(2027, 3, 18));
      expect(await db.financeDao.fundBalance(StoreDemoIds.romeFund), 93000);
      final FundRow sofa = (await db.financeDao.getFund(
        StoreDemoIds.sofaFund,
      ))!;
      expect(sofa.targetAmount, isNull);
    });

    test('Luka has activity from the last hours', () async {
      final DateTime now = DateTime(2026, 11, 18, 14, 30);
      await seed(now, 'en');
      final DateTime since = now.subtract(const Duration(hours: 6));
      final ticked = await db.listsDao
          .watchItemsCheckedBy(
            StoreDemoIds.partnership,
            StoreDemoIds.luka,
            since,
            limit: 10,
          )
          .first;
      expect(ticked, hasLength(3));
      final expenses = await db.financeDao
          .watchExpensesCreatedBy(
            StoreDemoIds.partnership,
            StoreDemoIds.luka,
            since,
            limit: 10,
          )
          .first;
      expect(expenses, hasLength(1));
      final events = await db.eventsDao
          .watchCreatedBy(
            StoreDemoIds.partnership,
            StoreDemoIds.luka,
            since,
            limit: 10,
          )
          .first;
      expect(events, hasLength(1));
    });
  });

  group('demo dependency graph', () {
    tearDown(() async {
      await stopBackgroundServices();
      await getIt.reset();
    });

    test('swaps out Supabase and lands signed in and paired', () async {
      await configureStoreDemoDependencies();

      expect(getIt<RemoteStore>(), isA<FakeRemoteStore>());
      expect(getIt<AuthRepository>(), isA<FakeAuthRepository>());
      expect(getIt.checkLazySingletonInstanceExists<SupabaseClient>(), isFalse);
      expect(await getIt<HintStore>().claim('any'), isFalse);

      await StoreDemoSeeder(getIt<AppDatabase>())
          .seed(now: DateTime.now(), languageCode: 'en');
      signInStoreDemoUser(DateTime.now());
      getIt<SessionCubit>().start();
      final SessionReady state = await getIt<SessionCubit>().stream
          .where((SessionState s) => s is SessionReady)
          .cast<SessionReady>()
          .first;
      expect(state.user.displayName, 'Ana');
      expect(state.partnership.currency, 'EUR');
      expect(getIt.checkLazySingletonInstanceExists<SupabaseClient>(), isFalse);
    });
  });

  group('StoreDemoScreen', () {
    test('parses every name and rejects others', () {
      for (final StoreDemoScreen s in StoreDemoScreen.values) {
        expect(StoreDemoScreen.parse(s.name), s);
      }
      expect(StoreDemoScreen.values.map((s) => s.name), <String>[
        'home',
        'list',
        'shopping',
        'money',
        'overview',
        'expense',
        'calendar',
        'goal',
        'paywall',
      ]);
      expect(StoreDemoScreen.parse(''), isNull);
      expect(StoreDemoScreen.parse('nope'), isNull);
    });

    test('picks the right route', () {
      expect(
        StoreDemoScreen.list.routes.last,
        isA<ListDetailRoute>().having(
          (r) => r.args!.listId,
          'listId',
          StoreDemoIds.groceriesList,
        ),
      );
      expect(
        StoreDemoScreen.shopping.routes.last.routeName,
        ShoppingModeRoute.name,
      );
      expect(
        StoreDemoScreen.overview.routes.last.routeName,
        SpendingOverviewRoute.name,
      );
      expect(
        StoreDemoScreen.goal.routes.last,
        isA<FundDetailRoute>().having(
          (r) => r.args!.fundId,
          'fundId',
          StoreDemoIds.romeFund,
        ),
      );
      for (final StoreDemoScreen s in <StoreDemoScreen>[
        StoreDemoScreen.home,
        StoreDemoScreen.money,
        StoreDemoScreen.expense,
        StoreDemoScreen.calendar,
      ]) {
        expect(s.routes.single.routeName, HomeShellRoute.name);
      }
      expect(
        StoreDemoScreen.money.routes.single.initialChildren!.single.routeName,
        FinanceRoute.name,
      );
      expect(
        StoreDemoScreen
            .calendar
            .routes
            .single
            .initialChildren!
            .single
            .routeName,
        CalendarRoute.name,
      );
      expect(StoreDemoScreen.expense.opensExpenseSheet, isTrue);
      expect(StoreDemoScreen.money.opensExpenseSheet, isFalse);
    });
  });

  group('flag off', () {
    test('demo mode is off and inert by default', () {
      expect(StoreDemo.enabled, isFalse);
      expect(StoreDemo.screen, isEmpty);
      expect(StoreDemo.forceLocale, isEmpty);
    });

    test('the normal environments never register demo overrides', () async {
      await configureDependencies(env: Environment.test);
      addTearDown(getIt.reset);
      expect(await getIt<HintStore>().claim('k'), isTrue);
    });
  });
}
