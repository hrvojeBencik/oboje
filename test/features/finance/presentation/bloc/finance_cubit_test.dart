import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/util/undo_snackbar.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/usecases/delete_transaction_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_funds_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_summary_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_transactions_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/finance_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/finance_state.dart';

class _MockWatchMonthSummary extends Mock implements WatchMonthSummaryUseCase {}

class _MockWatchTransactions extends Mock implements WatchTransactionsUseCase {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchFunds extends Mock implements WatchFundsUseCase {}

class _MockDeleteTransaction extends Mock implements DeleteTransactionUseCase {}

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

MonthSummary _summary() => MonthSummary(
  month: DateTime.utc(2026, 3),
  spend: 0,
  income: 0,
  expenseCount: 0,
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
    FinanceCubit.undoDelay = kUndoDelay;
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

  test('receiptIds follow the transactions that have a live receipt', () async {
    final AppDatabase realDb = AppDatabase.forTesting();
    addTearDown(() => realDb.close());
    final CurrentPartnership realCurrent = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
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
      clock,
      realCurrent,
      realDb,
    );
    addTearDown(cubit.close);

    final Transaction t = await repository.addTransaction(
      amount: 1000,
      type: TransactionType.expense,
      paidBy: Payer.user1,
      occurredOn: DateTime.utc(2026, 3, 2),
    );
    cubit.start();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((cubit.state as FinanceLoaded).receiptIds, isEmpty);

    await realDb.attachmentsDao.insertLocal(
      AttachmentsCompanion.insert(
        id: 'a1',
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        parentType: AttachmentParent.transaction,
        parentId: t.id,
        width: 1,
        height: 1,
        position: 0,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((cubit.state as FinanceLoaded).receiptIds, {t.id});

    await repository.deleteTransaction(t.id);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((cubit.state as FinanceLoaded).receiptIds, isEmpty);
  });
}
