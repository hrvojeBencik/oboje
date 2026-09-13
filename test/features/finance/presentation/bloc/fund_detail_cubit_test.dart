import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/finance_failure.dart';
import 'package:twogether_app/features/finance/domain/usecases/delete_fund_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_fund_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_transactions_use_case.dart';
import 'package:twogether_app/features/finance/presentation/bloc/fund_detail_cubit.dart';
import 'package:twogether_app/features/finance/presentation/bloc/fund_detail_state.dart';

class _MockWatchFund extends Mock implements WatchFundUseCase {}

class _MockWatchTransactions extends Mock implements WatchTransactionsUseCase {}

class _MockDeleteFund extends Mock implements DeleteFundUseCase {}

Fund _fund({int balance = 0}) =>
    Fund(id: 'f1', name: 'Italy trip', icon: 'plane', balance: balance);

Transaction _deposit(String id) => Transaction(
  id: id,
  amount: 5000,
  type: TransactionType.fundDeposit,
  fundId: 'f1',
  paidBy: Payer.shared,
  occurredOn: DateTime.utc(2026, 3, 1),
  createdBy: 'u1',
  updatedAt: DateTime.utc(2026, 3, 1),
);

void main() {
  late _MockWatchFund watchFund;
  late _MockWatchTransactions watchTransactions;
  late _MockDeleteFund deleteFund;
  late AppDatabase db;
  late CurrentPartnership current;
  late StreamController<Fund?> fundController;
  late StreamController<List<Transaction>> historyController;

  FundDetailCubit buildCubit() => FundDetailCubit(
    'f1',
    watchFund,
    watchTransactions,
    deleteFund,
    current,
    db,
  );

  setUp(() {
    watchFund = _MockWatchFund();
    watchTransactions = _MockWatchTransactions();
    deleteFund = _MockDeleteFund();
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    fundController = StreamController<Fund?>.broadcast();
    historyController = StreamController<List<Transaction>>.broadcast();
    when(() => watchFund('f1')).thenAnswer((_) => fundController.stream);
    when(() => watchTransactions(fundId: 'f1'))
        .thenAnswer((_) => historyController.stream);
  });

  tearDown(() async {
    await fundController.close();
    await historyController.close();
    await db.close();
  });

  blocTest<FundDetailCubit, FundDetailState>(
    'start emits loaded with the fund and its history once both streams '
    'deliver',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      fundController.add(_fund(balance: 5000));
      historyController.add([_deposit('t1')]);
    },
    verify: (cubit) {
      final state = cubit.state as FundDetailLoaded;
      expect(state.fund.balance, 5000);
      expect(state.history, [_deposit('t1')]);
    },
  );

  blocTest<FundDetailCubit, FundDetailState>(
    'emits missing once the fund stream reports null (deleted)',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      fundController.add(_fund());
      historyController.add(const []);
      fundController.add(null);
    },
    expect: () => [
      FundDetailState.loaded(_fund(), const []),
      const FundDetailState.missing(),
    ],
  );

  blocTest<FundDetailCubit, FundDetailState>(
    'deleteFund delegates to the use case',
    build: buildCubit,
    setUp: () => when(() => deleteFund('f1')).thenAnswer((_) async {}),
    act: (cubit) => cubit.deleteFund(),
    verify: (_) => verify(() => deleteFund('f1')).called(1),
  );

  test('deleteFund propagates FinanceFailure(fund_not_empty)', () async {
    // `thenAnswer` (not `thenThrow`) so the throw happens inside the
    // async closure and surfaces as a rejected Future, matching how the
    // real use case would fail — `thenThrow` on a `Future`-returning
    // method throws synchronously instead, which `expectLater` below
    // can't observe as a Future error.
    when(() => deleteFund('f1'))
        .thenAnswer((_) async => throw const FinanceFailure('fund_not_empty'));
    final cubit = buildCubit();

    await expectLater(
      cubit.deleteFund(),
      throwsA(
        isA<FinanceFailure>().having((e) => e.code, 'code', 'fund_not_empty'),
      ),
    );

    await cubit.close();
  });
}
