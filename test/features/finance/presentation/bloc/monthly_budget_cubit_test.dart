import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/edit_monthly_budget_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/monthly_budget_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/monthly_budget_state.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/usecases/set_partnership_monthly_budget_use_case.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';

class _MockWatchMonth extends Mock implements WatchMonthTransactionsUseCase {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockSetBudget extends Mock
    implements SetPartnershipMonthlyBudgetUseCase {}

class _MockSession extends Mock implements SessionCubit {}

class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;
  @override
  DateTime now() => current;
}

Category _cat(String id, {String name = 'Groceries', String icon = 'cart'}) =>
    Category(
      id: id,
      name: name,
      icon: icon,
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );

Transaction _txn(
  String id,
  int amount, {
  TransactionType type = TransactionType.expense,
  String? categoryId = 'c1',
  DateTime? on,
}) => Transaction(
  id: id,
  amount: amount,
  type: type,
  categoryId: categoryId,
  paidBy: Payer.user1,
  occurredOn: on ?? DateTime(2026, 3, 10),
  createdBy: 'u1',
  updatedAt: DateTime(2026, 3, 10),
);

class _MockGuestSpace extends Mock implements GuestSpaceService {}

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime(2026));
  });

  group('MonthlyBudgetCubit', () {
    late _MockWatchMonth watchMonth;
    late _MockWatchCategories watchCategories;
    late _MutableClock clock;
    late CurrentPartnership current;
    late AppDatabase db;
    late MemoryHintStore hints;
    late StreamController<List<Transaction>> marchTxns;
    late StreamController<List<Transaction>> aprilTxns;
    late StreamController<List<Category>> categories;

    MonthlyBudgetCubit buildCubit() => MonthlyBudgetCubit(
      watchMonth,
      watchCategories,
      clock,
      current,
      db,
      hints,
    );

    setUp(() {
      watchMonth = _MockWatchMonth();
      watchCategories = _MockWatchCategories();
      clock = _MutableClock(DateTime(2026, 3, 20));
      current = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'u1',
          partnerId: 'u2',
          currency: 'EUR',
          user1Id: 'u1',
        );
      db = AppDatabase.forTesting();
      hints = MemoryHintStore();
      marchTxns = StreamController<List<Transaction>>.broadcast();
      aprilTxns = StreamController<List<Transaction>>.broadcast();
      categories = StreamController<List<Category>>.broadcast();

      when(() => watchMonth(DateTime(2026, 3)))
          .thenAnswer((_) => marchTxns.stream);
      when(() => watchMonth(DateTime(2026, 4)))
          .thenAnswer((_) => aprilTxns.stream);
      when(() => watchCategories()).thenAnswer((_) => categories.stream);
    });

    tearDown(() async {
      await marchTxns.close();
      await aprilTxns.close();
      await categories.close();
      await db.close();
    });

    test('emits empty without limit, then active when limit is set and '
        'ignores non-expenses / system categories', () async {
      final MonthlyBudgetCubit cubit = buildCubit()..start();
      addTearDown(cubit.close);

      expect(cubit.state, const MonthlyBudgetState.loading());

      marchTxns.add([
        _txn('e1', 35000),
        _txn('inc', 200000, type: TransactionType.income),
        _txn('settle', 10000, type: TransactionType.settlement),
        _txn('sys', 5000, categoryId: 'sys'),
      ]);
      categories.add([
        _cat('c1'),
        _cat('sys', name: 'Settle up', icon: 'wallet'),
      ]);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, const MonthlyBudgetState.empty());

      // Partner or user sets a €500 limit.
      current.updateMonthlyBudgetCents(50000);
      expect(
        cubit.state,
        MonthlyBudgetState.active(
          MonthlyBudget(
            month: DateTime(2026, 3),
            limit: 50000,
            spent: 35000,
            daysLeft: 12,
          ),
        ),
      );
    });

    test(
      'updates when SyncEngine applies a newer partnerships row to Drift',
      () async {
        final DateTime t0 = DateTime.utc(2026, 3, 1);
        await db.partnershipDao.applyRemote(
          PartnershipRow(
            id: 'p1',
            user1Id: 'u1',
            user2Id: 'u2',
            inviteCode: 'ABC123',
            inviteExpiresAt: t0,
            status: PartnershipStatus.active,
            currency: 'EUR',
            monthlyBudgetCents: null,
            createdAt: t0,
            updatedAt: t0,
          ),
        );

        final MonthlyBudgetCubit cubit = buildCubit()..start();
        addTearDown(cubit.close);

        marchTxns.add([_txn('e1', 20000)]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(cubit.state, const MonthlyBudgetState.empty());

        // Simulate partner updating limit -> SyncEngine applies to Drift.
        await db.partnershipDao.applyRemote(
          PartnershipRow(
            id: 'p1',
            user1Id: 'u1',
            user2Id: 'u2',
            inviteCode: 'ABC123',
            inviteExpiresAt: t0,
            status: PartnershipStatus.active,
            currency: 'EUR',
            monthlyBudgetCents: 80000,
            createdAt: t0,
            updatedAt: t0.add(const Duration(minutes: 5)),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(current.monthlyBudgetCents, 80000);
        expect(
          cubit.state,
          MonthlyBudgetState.active(
            MonthlyBudget(
              month: DateTime(2026, 3),
              limit: 80000,
              spent: 20000,
              daysLeft: 12,
            ),
          ),
        );
      },
    );

    test(
      'a limit pulled into Drift before the screen opened is shown',
      () async {
        final DateTime t0 = DateTime.utc(2026, 3, 1);
        await db.partnershipDao.applyRemote(
          PartnershipRow(
            id: 'p1',
            user1Id: 'u1',
            user2Id: 'u2',
            inviteCode: 'ABC123',
            inviteExpiresAt: t0,
            status: PartnershipStatus.active,
            currency: 'EUR',
            monthlyBudgetCents: 50000,
            createdAt: t0,
            updatedAt: t0,
          ),
        );
        expect(current.monthlyBudgetCents, isNull);

        final MonthlyBudgetCubit cubit = buildCubit()..start();
        addTearDown(cubit.close);
        marchTxns.add([_txn('e1', 20000)]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect((cubit.state as MonthlyBudgetActive).budget.limit, 50000);
      },
    );

    test(
      'a change after midnight on the 1st moves on to the new month',
      () async {
        current.updateMonthlyBudgetCents(60000);
        final MonthlyBudgetCubit cubit = buildCubit()..start();
        addTearDown(cubit.close);
        marchTxns.add([_txn('e1', 30000)]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(Duration.zero);

        // The app stays open: no resume, only new data.
        clock.current = DateTime(2026, 4, 1, 0, 5);
        marchTxns.add([_txn('e1', 30000), _txn('e2', 100)]);
        await Future<void>.delayed(Duration.zero);
        aprilTxns.add([_txn('e3', 4000, on: DateTime(2026, 4, 1))]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(Duration.zero);

        final MonthlyBudget budget =
            (cubit.state as MonthlyBudgetActive).budget;
        expect(budget.month, DateTime(2026, 4));
        expect(budget.spent, 4000);
      },
    );

    test('refreshIfDateChanged updates daysLeft on new day and rolls over on '
        'the 1st of the next month', () async {
      current.updateMonthlyBudgetCents(60000);
      final MonthlyBudgetCubit cubit = buildCubit()..start();
      addTearDown(cubit.close);

      marchTxns.add([_txn('e1', 30000)]);
      categories.add([_cat('c1')]);
      await Future<void>.delayed(Duration.zero);

      expect(
        (cubit.state as MonthlyBudgetActive).budget.daysLeft,
        12, // Mar 20..31
      );

      // Next day in same month: daysLeft decreases without re-querying.
      clock.current = DateTime(2026, 3, 21);
      cubit.refreshIfDateChanged();
      expect((cubit.state as MonthlyBudgetActive).budget.daysLeft, 11);

      // Rollover to April 1: subscribes to April and resets spent to 0.
      clock.current = DateTime(2026, 4, 1);
      cubit.refreshIfDateChanged();
      aprilTxns.add(const []);
      categories.add([_cat('c1')]);
      await Future<void>.delayed(Duration.zero);

      expect(
        cubit.state,
        MonthlyBudgetState.active(
          MonthlyBudget(
            month: DateTime(2026, 4),
            limit: 60000,
            spent: 0,
            daysLeft: 30,
          ),
        ),
      );
    });

    test(
      'tracks budget.monthly_exceeded once per calendar month in HintStore',
      () async {
        final List<AnalyticsRecord> records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
        addTearDown(() => Analytics.debugRecorder = null);

        current.updateMonthlyBudgetCents(50000);
        final MonthlyBudgetCubit cubit = buildCubit()..start();
        addTearDown(cubit.close);

        // Within limit -> no event.
        marchTxns.add([_txn('e1', 50000)]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(Duration.zero);
        expect(records, isEmpty);

        // Above limit -> fires once for 2026-03.
        marchTxns.add([_txn('e1', 50000), _txn('e2', 100)]);
        await Future<void>.delayed(Duration.zero);
        expect(records, hasLength(1));
        expect(records.single.type, AnalyticsEvent.budgetMonthlyExceeded);
        expect(records.single.props, isNull);
        expect(await hints.isClaimed('budget_exceeded_2026-03'), isTrue);

        // Further spending in the same month does not fire again.
        marchTxns.add([_txn('e1', 50000), _txn('e2', 100), _txn('e3', 200)]);
        await Future<void>.delayed(Duration.zero);
        expect(records, hasLength(1));

        // Next month exceeding fires once for 2026-04.
        clock.current = DateTime(2026, 4, 2);
        cubit.refreshIfDateChanged();
        aprilTxns.add([_txn('e4', 60000, on: DateTime(2026, 4, 2))]);
        categories.add([_cat('c1')]);
        await Future<void>.delayed(Duration.zero);
        expect(records, hasLength(2));
        expect(await hints.isClaimed('budget_exceeded_2026-04'), isTrue);
      },
    );
  });

  group('EditMonthlyBudgetCubit', () {
    late FakePartnershipRepository repository;
    late _MockSession session;
    late CurrentPartnership current;

    EditMonthlyBudgetCubit buildCubit() => EditMonthlyBudgetCubit(
      SetPartnershipMonthlyBudgetUseCase(
        repository,
        current,
        _MockGuestSpace(),
      ),
      session,
      current,
    );

    setUp(() {
      repository = FakePartnershipRepository()
        ..setCurrent(
          Partnership(
            id: 'p1',
            user1Id: 'u1',
            user2Id: 'u2',
            inviteCode: 'ABC123',
            inviteExpiresAt: DateTime.utc(2026, 4, 1),
            status: PartnershipStatus.active,
            currency: 'EUR',
          ),
        );
      session = _MockSession();
      when(() => session.isOffline).thenReturn(false);
      current = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'u1',
          partnerId: 'u2',
          currency: 'EUR',
          user1Id: 'u1',
        );
    });

    test('starts empty without a limit, saves positive amount, updates '
        'CurrentPartnership and marks done', () async {
      final EditMonthlyBudgetCubit cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state.amountInput, '');
      expect(cubit.state.hasExistingLimit, isFalse);
      expect(cubit.canSave, isFalse);

      for (final String k in ['8', '0', '0']) {
        cubit.keyPressed(k);
      }
      expect(cubit.canSave, isTrue);

      await cubit.save();

      expect(repository.setMonthlyBudgetCalls, [80000]);
      expect(current.monthlyBudgetCents, 80000);
      expect(cubit.state.done, isTrue);
      expect(cubit.state.errorCode, isNull);
    });

    test('prefills existing limit and removes it on remove()', () async {
      current.updateMonthlyBudgetCents(125050);
      final EditMonthlyBudgetCubit cubit = buildCubit();
      addTearDown(cubit.close);

      expect(cubit.state.amountInput, '1250,50');
      expect(cubit.state.hasExistingLimit, isTrue);

      await cubit.remove();

      expect(repository.setMonthlyBudgetCalls, [null]);
      expect(current.monthlyBudgetCents, isNull);
      expect(cubit.state.done, isTrue);
    });

    test(
      'reports offline error without calling RPC when session is offline',
      () async {
        when(() => session.isOffline).thenReturn(true);
        final EditMonthlyBudgetCubit cubit = buildCubit();
        addTearDown(cubit.close);

        cubit.keyPressed('5');
        cubit.keyPressed('0');
        cubit.keyPressed('0');
        await cubit.save();

        expect(repository.setMonthlyBudgetCalls, isEmpty);
        expect(cubit.state.errorCode, 'offline');
        expect(cubit.state.done, isFalse);
      },
    );

    test('maps repository offline and generic failures cleanly', () async {
      repository.failWith = 'offline';
      final EditMonthlyBudgetCubit cubit = buildCubit();
      addTearDown(cubit.close);

      cubit.keyPressed('5');
      cubit.keyPressed('0');
      await cubit.save();
      expect(cubit.state.errorCode, 'offline');

      // Typing clears the error.
      cubit.keyPressed('0');
      expect(cubit.state.errorCode, isNull);

      repository.failWith = 'no_active_partnership';
      await cubit.save();
      expect(cubit.state.errorCode, 'failed');
      expect(cubit.state.done, isFalse);
    });

    test('a server that never answers gives the sheet back', () async {
      final Duration before = EditMonthlyBudgetCubit.requestTimeout;
      EditMonthlyBudgetCubit.requestTimeout = const Duration(milliseconds: 10);
      addTearDown(() => EditMonthlyBudgetCubit.requestTimeout = before);
      final _MockSetBudget stalled = _MockSetBudget();
      when(() => stalled(any())).thenAnswer((_) => Completer<void>().future);
      final EditMonthlyBudgetCubit cubit = EditMonthlyBudgetCubit(
        stalled,
        session,
        current,
      );
      addTearDown(cubit.close);

      cubit.keyPressed('5');
      await cubit.save();

      expect(cubit.state.isBusy, isFalse);
      expect(cubit.state.errorCode, 'offline');
    });

    test('holding a digit key never overflows the amount', () {
      final EditMonthlyBudgetCubit cubit = buildCubit();
      addTearDown(cubit.close);
      for (int i = 0; i < 25; i++) {
        cubit.keyPressed('9');
      }
      expect(cubit.state.amountInput, '9999999999');
      expect(cubit.parsedAmount, 999999999900);
      cubit.keyPressed(',');
      cubit.keyPressed('5');
      expect(cubit.parsedAmount, 999999999950);
    });

    test('tracks budget.monthly_set for set, changed, and cleared', () async {
      final List<AnalyticsRecord> records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
      addTearDown(() => Analytics.debugRecorder = null);

      // Set initial limit.
      final EditMonthlyBudgetCubit first = buildCubit();
      addTearDown(first.close);
      first.keyPressed('5');
      first.keyPressed('0');
      first.keyPressed('0');
      await first.save();
      expect(records.single.type, AnalyticsEvent.budgetMonthlySet);
      expect(records.single.props, <String, Object?>{'action': 'set'});

      // Change existing limit.
      final EditMonthlyBudgetCubit second = buildCubit();
      addTearDown(second.close);
      second.keyPressed('clear');
      second.keyPressed('7');
      second.keyPressed('0');
      second.keyPressed('0');
      await second.save();
      expect(records.last.type, AnalyticsEvent.budgetMonthlySet);
      expect(records.last.props, <String, Object?>{'action': 'changed'});

      // Clear existing limit.
      final EditMonthlyBudgetCubit third = buildCubit();
      addTearDown(third.close);
      await third.remove();
      expect(records.last.type, AnalyticsEvent.budgetMonthlySet);
      expect(records.last.props, <String, Object?>{'action': 'cleared'});

      // Failed save does not record.
      records.clear();
      repository.failWith = 'offline';
      final EditMonthlyBudgetCubit failed = buildCubit();
      addTearDown(failed.close);
      failed.keyPressed('1');
      failed.keyPressed('0');
      failed.keyPressed('0');
      await failed.save();
      expect(records, isEmpty);
    });
  });
}
