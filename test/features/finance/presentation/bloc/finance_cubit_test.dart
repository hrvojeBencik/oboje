import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/entities/month_summary.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/transaction_day_group.dart';
import 'package:twogether_app/features/finance/domain/usecases/add_category_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/add_transaction_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/delete_transaction_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_funds_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_month_summary_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_transactions_use_case.dart';
import 'package:twogether_app/features/finance/presentation/bloc/finance_cubit.dart';
import 'package:twogether_app/features/finance/presentation/bloc/finance_state.dart';

class _MockWatchMonthSummary extends Mock implements WatchMonthSummaryUseCase {}

class _MockWatchTransactions extends Mock implements WatchTransactionsUseCase {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchFunds extends Mock implements WatchFundsUseCase {}

class _MockDeleteTransaction extends Mock implements DeleteTransactionUseCase {}

class _MockAddCategory extends Mock implements AddCategoryUseCase {}

class _MockAddTransaction extends Mock implements AddTransactionUseCase {}

Transaction _txn(
  String id, {
  DateTime? occurredOn,
  String? categoryId = 'c1',
  Payer paidBy = Payer.user1,
  int amount = 1000,
  TransactionType type = TransactionType.expense,
}) => Transaction(
  id: id,
  amount: amount,
  type: type,
  categoryId: categoryId,
  paidBy: paidBy,
  occurredOn: occurredOn ?? DateTime.utc(2026, 3, 15),
  createdBy: 'u1',
  updatedAt: occurredOn ?? DateTime.utc(2026, 3, 15),
);

MonthSummary _summary({int settleUp = 0, int? rawDifference}) => MonthSummary(
  month: DateTime.utc(2026, 3),
  spend: 0,
  income: 0,
  settleUp: settleUp,
  // Real summaries always have rawDifference == 2 * settleUp (see
  // DriftFinanceRepository._summarize); default to that so tests that
  // don't care about the distinction stay consistent.
  rawDifference: rawDifference ?? settleUp * 2,
);

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime.utc(2026));
    registerFallbackValue(TransactionType.expense);
    registerFallbackValue(Payer.shared);
    registerFallbackValue(CategoryKind.expense);
  });

  late _MockWatchMonthSummary watchMonthSummary;
  late _MockWatchTransactions watchTransactions;
  late _MockWatchCategories watchCategories;
  late _MockWatchFunds watchFunds;
  late _MockDeleteTransaction deleteTransaction;
  late _MockAddCategory addCategory;
  late _MockAddTransaction addTransaction;
  late AppDatabase db;
  late CurrentPartnership current;
  late StreamController<MonthSummary> summaryController;
  late StreamController<List<Transaction>> transactionsController;
  late StreamController<List<Category>> categoriesController;
  late StreamController<List<Fund>> fundsController;
  final now = DateTime.utc(2026, 3, 15);

  FinanceCubit buildCubit() => FinanceCubit(
    watchMonthSummary,
    watchTransactions,
    watchCategories,
    watchFunds,
    deleteTransaction,
    addCategory,
    addTransaction,
    FixedClock(now),
    current,
    db,
  );

  setUp(() {
    watchMonthSummary = _MockWatchMonthSummary();
    watchTransactions = _MockWatchTransactions();
    watchCategories = _MockWatchCategories();
    watchFunds = _MockWatchFunds();
    deleteTransaction = _MockDeleteTransaction();
    addCategory = _MockAddCategory();
    addTransaction = _MockAddTransaction();
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    summaryController = StreamController<MonthSummary>.broadcast();
    transactionsController = StreamController<List<Transaction>>.broadcast();
    categoriesController = StreamController<List<Category>>.broadcast();
    fundsController = StreamController<List<Fund>>.broadcast();

    when(() => watchMonthSummary(any()))
        .thenAnswer((_) => summaryController.stream);
    when(
      () => watchTransactions(
        from: any(named: 'from'),
        to: any(named: 'to'),
        categoryId: any(named: 'categoryId'),
        fundId: any(named: 'fundId'),
        paidBy: any(named: 'paidBy'),
      ),
    ).thenAnswer((_) => transactionsController.stream);
    when(() => watchCategories())
        .thenAnswer((_) => categoriesController.stream);
    when(() => watchFunds()).thenAnswer((_) => fundsController.stream);
    when(() => deleteTransaction(any())).thenAnswer((_) async {});
    FinanceCubit.undoDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    FinanceCubit.undoDelay = const Duration(seconds: 8);
    await summaryController.close();
    await transactionsController.close();
    await categoriesController.close();
    await fundsController.close();
    await db.close();
  });

  void emitAll({
    MonthSummary? summary,
    List<Transaction> txns = const [],
    List<Category> categories = const [],
    List<Fund> funds = const [],
  }) {
    summaryController.add(summary ?? _summary());
    transactionsController.add(txns);
    categoriesController.add(categories);
    fundsController.add(funds);
  }

  group('grouping', () {
    blocTest<FinanceCubit, FinanceState>(
      'buckets transactions by day, most recent first',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        emitAll(
          txns: [
            _txn('t1', occurredOn: DateTime.utc(2026, 3, 10)),
            _txn('t2', occurredOn: DateTime.utc(2026, 3, 11)),
          ],
        );
      },
      verify: (cubit) {
        final state = cubit.state as FinanceLoaded;
        expect(state.groups, hasLength(2));
        expect(state.groups[0].day, DateTime(2026, 3, 11));
        expect(state.groups[1].day, DateTime(2026, 3, 10));
      },
    );
  });

  group('filters', () {
    blocTest<FinanceCubit, FinanceState>(
      'setCategoryFilter re-subscribes with the new categoryId and is '
      'reflected in state.categoryFilter',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        emitAll();
        cubit.setCategoryFilter('c1');
        emitAll();
      },
      verify: (cubit) {
        verify(
          () => watchTransactions(
            from: any(named: 'from'),
            to: any(named: 'to'),
            categoryId: 'c1',
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
          ),
        ).called(greaterThanOrEqualTo(1));
        final state = cubit.state as FinanceLoaded;
        expect(state.categoryFilter, 'c1');
      },
    );

    blocTest<FinanceCubit, FinanceState>(
      'setPayerFilter re-subscribes with the new payer',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        emitAll();
        cubit.setPayerFilter(Payer.shared);
        emitAll();
      },
      verify: (cubit) {
        verify(
          () => watchTransactions(
            from: any(named: 'from'),
            to: any(named: 'to'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: Payer.shared,
          ),
        ).called(greaterThanOrEqualTo(1));
        final state = cubit.state as FinanceLoaded;
        expect(state.payerFilter, Payer.shared);
      },
    );

    blocTest<FinanceCubit, FinanceState>(
      'setSegment switches segment without re-subscribing',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        emitAll();
        cubit.setSegment(FinanceSegment.funds);
      },
      verify: (cubit) {
        final state = cubit.state as FinanceLoaded;
        expect(state.segment, FinanceSegment.funds);
      },
    );
  });

  group('month navigation', () {
    blocTest<FinanceCubit, FinanceState>(
      'previousMonth/nextMonth move the month shown',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        emitAll();
        cubit.previousMonth();
        emitAll();
      },
      verify: (cubit) {
        final state = cubit.state as FinanceLoaded;
        expect(state.month, DateTime(2026, 2));
      },
    );
  });

  group('delete with undo', () {
    blocTest<FinanceCubit, FinanceState>(
      'deleteTransaction hides it immediately and commits after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        emitAll(txns: [_txn('t1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteTransaction('t1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (cubit) {
        final state = cubit.state as FinanceLoaded;
        expect(state.groups, isEmpty);
        verify(() => deleteTransaction('t1')).called(1);
      },
    );

    blocTest<FinanceCubit, FinanceState>(
      'undoDelete cancels the pending delete and restores the transaction',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        emitAll(txns: [_txn('t1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteTransaction('t1');
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (cubit) {
        final state = cubit.state as FinanceLoaded;
        expect(state.groups, hasLength(1));
        verifyNever(() => deleteTransaction('t1'));
      },
    );
  });

  group('settleUp', () {
    blocTest<FinanceCubit, FinanceState>(
      'does nothing while the balance is already zero',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        emitAll(summary: _summary());
        await Future<void>.delayed(Duration.zero);
        await cubit.settleUp();
      },
      verify: (_) {
        verifyNever(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        );
      },
    );

    blocTest<FinanceCubit, FinanceState>(
      'partner owes me: records an expense paid by the partner, reusing '
      'an existing "Settle up" category',
      build: buildCubit,
      setUp: () {
        when(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        ).thenAnswer((_) async => _txn('settle'));
      },
      act: (cubit) async {
        cubit.start();
        emitAll(
          summary: _summary(settleUp: 8520),
          categories: [
            const Category(
              id: 'settle-cat',
              name: 'Settle up',
              icon: 'wallet',
              color: '#7A6F68',
              kind: CategoryKind.expense,
            ),
          ],
        );
        await Future<void>.delayed(Duration.zero);
        await cubit.settleUp();
      },
      verify: (_) {
        verifyNever(
          () => addCategory(
            name: any(named: 'name'),
            icon: any(named: 'icon'),
            color: any(named: 'color'),
            kind: any(named: 'kind'),
          ),
        );
        verify(
          () => addTransaction(
            // settleUp (8520), the amount actually owed, not
            // rawDifference (17040): a `settlement` moves the balance by
            // twice its amount, so the owed amount alone closes the gap.
            amount: 8520,
            type: TransactionType.settlement,
            categoryId: 'settle-cat',
            fundId: null,
            paidBy: Payer.user2,
            occurredOn: now,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
      },
    );

    blocTest<FinanceCubit, FinanceState>(
      'I owe the partner: paid by me, and a missing "Settle up" category '
      'is created on demand',
      build: buildCubit,
      setUp: () {
        when(
          () => addCategory(
            name: any(named: 'name'),
            icon: any(named: 'icon'),
            color: any(named: 'color'),
            kind: any(named: 'kind'),
          ),
        ).thenAnswer(
          (_) async => const Category(
            id: 'new-cat',
            name: 'Settle up',
            icon: 'wallet',
            color: '#7A6F68',
            kind: CategoryKind.expense,
          ),
        );
        when(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        ).thenAnswer((_) async => _txn('settle'));
      },
      act: (cubit) async {
        cubit.start();
        emitAll(summary: _summary(settleUp: -3000));
        await Future<void>.delayed(Duration.zero);
        await cubit.settleUp();
      },
      verify: (_) {
        verify(
          () => addCategory(
            name: 'Settle up',
            icon: 'wallet',
            color: '#7A6F68',
            kind: CategoryKind.expense,
          ),
        ).called(1);
        verify(
          () => addTransaction(
            // settleUp (3000), not rawDifference (6000): see above.
            amount: 3000,
            type: TransactionType.settlement,
            categoryId: 'new-cat',
            fundId: null,
            paidBy: Payer.user1,
            occurredOn: now,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
      },
    );
  });

  group('settleUp end-to-end (real DriftFinanceRepository)', () {
    // Regression test for the settle-up fix: a settlement is a transfer,
    // not spend, so it must not double-count the settled amount as
    // spend. Recording it as a `settlement` of X (== settleUp.abs())
    // paid by the debtor shifts `rawDifference` by 2 * X, closing the
    // gap, while `spend` stays at the sum of the original expenses only.
    // Exercised against the real repository/DB so the fix is verified
    // end to end, not just against the mocked use cases above. Run for
    // both `isUser1` cases since the sign flip is perspective-dependent.
    Future<void> runScenario({required bool isUser1}) async {
      final AppDatabase realDb = AppDatabase.forTesting();
      addTearDown(() => realDb.close());
      final CurrentPartnership realCurrent = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: isUser1 ? 'u1' : 'u2',
          partnerId: isUser1 ? 'u2' : 'u1',
          currency: 'EUR',
          user1Id: 'u1',
        );
      final clock = FixedClock(now);
      final repository = DriftFinanceRepository(realDb, realCurrent, clock);
      final cubit = FinanceCubit(
        WatchMonthSummaryUseCase(repository),
        WatchTransactionsUseCase(repository),
        WatchCategoriesUseCase(repository),
        WatchFundsUseCase(repository),
        DeleteTransactionUseCase(repository),
        AddCategoryUseCase(repository),
        AddTransactionUseCase(repository),
        clock,
        realCurrent,
        realDb,
      );
      addTearDown(cubit.close);

      // user1 pays 100,00; user2 pays 20,00.
      await repository.addTransaction(
        amount: 10000,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: now,
      );
      await repository.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        paidBy: Payer.user2,
        occurredOn: now,
      );

      cubit.start();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // diff = 100,00 - 20,00 = 80,00 -> settleUp = +40,00 for user1
      // (partner owes me 40,00), -40,00 for user2 (isUser1 flips sign).
      final FinanceLoaded before = cubit.state as FinanceLoaded;
      expect(before.summary.settleUp, isUser1 ? 4000 : -4000);
      expect(before.summary.rawDifference, isUser1 ? 8000 : -8000);
      expect(before.summary.spend, 12000);

      await cubit.settleUp();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final FinanceLoaded after = cubit.state as FinanceLoaded;
      expect(after.summary.settleUp, 0);
      expect(after.summary.rawDifference, 0);
      // Spend stays at 120,00 (not 160,00): the settlement is a
      // transfer, not spend.
      expect(after.summary.spend, 12000);

      final List<Transaction> settlements = [
        for (final TransactionDayGroup group in after.groups)
          for (final Transaction t in group.transactions)
            if (t.type == TransactionType.settlement) t,
      ];
      expect(settlements, hasLength(1));
      expect(settlements.single.amount, 4000);
      expect(settlements.single.paidBy, Payer.user2);
    }

    test('isUser1 true: settling closes the full gap', () async {
      await runScenario(isUser1: true);
    });

    test('isUser1 false: settling closes the full gap', () async {
      await runScenario(isUser1: false);
    });
  });
}
