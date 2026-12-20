import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/testing/fake_photo_picker.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/attachments/data/photo_picker.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/attachments/domain/repositories/attachments_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/finance_failure.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';
import 'package:oboje_app/features/finance/domain/usecases/add_transaction_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/delete_transaction_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/update_transaction_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_fund_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_funds_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_transactions_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_state.dart';
import 'package:oboje_app/features/receipts/domain/warranty_presets.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchFunds extends Mock implements WatchFundsUseCase {}

class _MockWatchFund extends Mock implements WatchFundUseCase {}

class _MockWatchTransactions extends Mock implements WatchTransactionsUseCase {}

class _MockAddTransaction extends Mock implements AddTransactionUseCase {}

class _MockUpdateTransaction extends Mock implements UpdateTransactionUseCase {}

class _MockDeleteTransaction extends Mock implements DeleteTransactionUseCase {}

class _MockAttachments extends Mock implements AttachmentsRepository {}

Transaction _transaction({String id = 't1'}) => Transaction(
  id: id,
  amount: 6430,
  type: TransactionType.expense,
  categoryId: 'c1',
  paidBy: Payer.user1,
  occurredOn: DateTime.utc(2026, 3, 1),
  createdBy: 'u1',
  updatedAt: DateTime.utc(2026, 3, 1),
);

void main() {
  setUpAll(() {
    registerFallbackValue(TransactionType.expense);
    registerFallbackValue(AttachmentParent.transaction);
    registerFallbackValue(Payer.shared);
    registerFallbackValue(DateTime.utc(2026));
  });

  late _MockWatchCategories watchCategories;
  late _MockWatchFunds watchFunds;
  late _MockWatchFund watchFund;
  late _MockWatchTransactions watchTransactions;
  late _MockAddTransaction addTransaction;
  late _MockUpdateTransaction updateTransaction;
  late _MockDeleteTransaction deleteTransaction;
  late _MockAttachments attachments;
  late FakePhotoPicker picker;
  late FakeTextRecognizer recognizer;
  late AppDatabase db;
  late CurrentPartnership current;
  late PlusAccess plus;
  final now = DateTime.utc(2026, 3, 15);
  final defaultSubmitTimeout = AddTransactionCubit.submitTimeout;

  AddTransactionCubit buildCubit({
    AddTransactionPrefill? prefill,
    PhotoPicker? photoPicker,
    TextRecognizer? textRecognizer,
  }) => AddTransactionCubit(
    prefill,
    watchCategories,
    watchFunds,
    watchFund,
    watchTransactions,
    addTransaction,
    updateTransaction,
    deleteTransaction,
    FixedClock(now),
    current,
    db,
    attachments,
    photoPicker ?? picker,
    textRecognizer ?? recognizer,
    plus,
  );

  setUp(() {
    watchCategories = _MockWatchCategories();
    watchFunds = _MockWatchFunds();
    watchFund = _MockWatchFund();
    watchTransactions = _MockWatchTransactions();
    addTransaction = _MockAddTransaction();
    updateTransaction = _MockUpdateTransaction();
    deleteTransaction = _MockDeleteTransaction();
    attachments = _MockAttachments();
    picker = FakePhotoPicker();
    recognizer = FakeTextRecognizer();
    when(() => attachments.watchForTransaction(any()))
        .thenAnswer((_) => const Stream<List<Attachment>>.empty());
    when(() => attachments.removeAllForTransaction(any()))
        .thenAnswer((_) async {});
    when(() => attachments.reparentTransactionAttachments(any(), any()))
        .thenAnswer((_) async {});
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    plus = PlusAccess(current, FixedClock(now), StoreEntitlement())
      ..debugGrant = true;
    when(() => watchCategories()).thenAnswer((_) => const Stream.empty());
    when(() => watchFunds()).thenAnswer((_) => const Stream.empty());
    when(() => watchFund(any())).thenAnswer((_) => const Stream<Fund?>.empty());
    when(() => watchTransactions(from: any(named: 'from')))
        .thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await db.close();
    AddTransactionCubit.submitTimeout = defaultSubmitTimeout;
  });

  group('numpad normalisation', () {
    blocTest<AddTransactionCubit, AddTransactionState>(
      "'0' then '0' stays '0' (leading zero stripped)",
      build: buildCubit,
      act: (cubit) {
        cubit.keyPressed('0');
        cubit.keyPressed('0');
      },
      // The second '0' reproduces an identical `AddTransactionEditing`
      // (same amountInput and every other field), which `Cubit.emit`
      // treats as a no-op — only one state change actually goes out.
      expect: () => [
        isA<AddTransactionEditing>().having(
          (s) => s.amountInput,
          'amountInput',
          '0',
        ),
      ],
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      "'1', ',', '5' builds '1,5'",
      build: buildCubit,
      act: (cubit) {
        cubit.keyPressed('1');
        cubit.keyPressed(',');
        cubit.keyPressed('5');
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.amountInput, '1,5');
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'a third decimal digit is ignored',
      build: buildCubit,
      act: (cubit) {
        for (final key in ['1', ',', '5', '5', '5']) {
          cubit.keyPressed(key);
        }
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.amountInput, '1,55');
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'backspace removes the last character',
      build: buildCubit,
      act: (cubit) {
        cubit.keyPressed('6');
        cubit.keyPressed('4');
        cubit.keyPressed('backspace');
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.amountInput, '6');
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'backspace on an empty amount is a no-op',
      build: buildCubit,
      act: (cubit) => cubit.keyPressed('backspace'),
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.amountInput, '');
      },
    );
  });

  group('even split', () {
    setUp(() {
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenAnswer((_) async => _transaction());
    });

    Future<void> submitWith(AddTransactionCubit cubit, {Payer? payer}) async {
      cubit.keyPressed('9');
      cubit.selectCategory('c1');
      if (payer != null) cubit.selectPayer(payer);
      await cubit.submit();
    }

    int sentBps() =>
        verify(
              () => addTransaction(
                amount: any(named: 'amount'),
                type: any(named: 'type'),
                categoryId: any(named: 'categoryId'),
                fundId: any(named: 'fundId'),
                paidBy: any(named: 'paidBy'),
                occurredOn: any(named: 'occurredOn'),
                user1ShareBps: captureAny(named: 'user1ShareBps'),
                note: any(named: 'note'),
                sourceItemId: any(named: 'sourceItemId'),
              ),
            ).captured.single
            as int;

    test('a new expense is saved as an even 50/50 split', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await submitWith(cubit);
      expect(sentBps(), 5000);
    });

    test('a user2 expense is 5000 too', () async {
      current.set(
        partnershipId: 'p1',
        userId: 'u2',
        partnerId: 'u1',
        currency: 'EUR',
        user1Id: 'u1',
      );
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await submitWith(cubit, payer: Payer.user1);
      expect(sentBps(), 5000);
    });

    test('a joint payment is saved as 50/50', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      await submitWith(cubit, payer: Payer.shared);
      expect(sentBps(), 5000);
    });

    test('editing an old uneven split keeps the stored share', () async {
      when(
        () => updateTransaction(
          any(),
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          clearCategory: any(named: 'clearCategory'),
          fundId: any(named: 'fundId'),
          clearFund: any(named: 'clearFund'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          clearNote: any(named: 'clearNote'),
        ),
      ).thenAnswer((_) async {});
      final cubit = buildCubit(
        prefill: AddTransactionPrefill.existing(
          _transaction().copyWith(user1ShareBps: 7000),
        ),
      );
      addTearDown(cubit.close);
      cubit.keyPressed('1');
      await cubit.submit();
      verify(
        () => updateTransaction(
          any(),
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          clearCategory: any(named: 'clearCategory'),
          fundId: any(named: 'fundId'),
          clearFund: any(named: 'clearFund'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: 7000,
          note: any(named: 'note'),
          clearNote: any(named: 'clearNote'),
        ),
      ).called(1);
    });
  });

  group('warranty preset', () {
    test('picking another expense date drops the preset, so warranty.set '
        'reports custom instead of a stale 1y', () async {
      final events = <String>[];
      Analytics.debugRecorder = (e) {
        if (e.type == AnalyticsEvent.warrantySet) {
          events.add(e.props!['preset']! as String);
        }
      };
      addTearDown(() => Analytics.debugRecorder = null);
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
          warrantyUntil: any(named: 'warrantyUntil'),
          repeat: any(named: 'repeat'),
        ),
      ).thenAnswer((_) async => _transaction());
      final cubit = buildCubit();

      cubit.selectDate(DateTime(2026, 3, 10));
      cubit.selectWarranty(
        DateTime(2027, 3, 10),
        preset: WarrantyPreset.oneYear,
      );
      cubit.selectDate(DateTime(2026, 3, 20));
      cubit.keyPressed('9');
      cubit.selectCategory('c1');
      await cubit.submit();

      expect(events, <String>['custom']);
      await cubit.close();
    });
  });

  group('submit', () {
    setUp(() {
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenAnswer((_) async => _transaction());
    });

    blocTest<AddTransactionCubit, AddTransactionState>(
      'expense: submits TransactionType.expense with the chosen category '
      'and payer, ending in saved(transaction)',
      build: buildCubit,
      act: (cubit) {
        for (final key in ['6', '4', ',', '3']) {
          cubit.keyPressed(key);
        }
        cubit.selectCategory('c1');
        return cubit.submit();
      },
      verify: (cubit) {
        verify(
          () => addTransaction(
            amount: 6430,
            type: TransactionType.expense,
            categoryId: 'c1',
            fundId: null,
            paidBy: Payer.user1,
            occurredOn: now,
            user1ShareBps: 5000,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
        expect(cubit.state, AddTransactionState.saved(_transaction()));
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'income: submits TransactionType.income',
      build: buildCubit,
      act: (cubit) async {
        cubit.typeChanged(AddTransactionType.income);
        cubit.keyPressed('5');
        cubit.selectCategory('c2');
        await cubit.submit();
      },
      verify: (_) {
        verify(
          () => addTransaction(
            amount: 500,
            type: TransactionType.income,
            categoryId: 'c2',
            fundId: null,
            paidBy: Payer.user1,
            occurredOn: now,
            user1ShareBps: 5000,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'fund: submits TransactionType.fundDeposit paid by Payer.shared',
      build: buildCubit,
      act: (cubit) async {
        cubit.typeChanged(AddTransactionType.fund);
        cubit.keyPressed('9');
        cubit.selectFund('f1');
        await cubit.submit();
      },
      verify: (_) {
        verify(
          () => addTransaction(
            amount: 900,
            type: TransactionType.fundDeposit,
            categoryId: null,
            fundId: 'f1',
            paidBy: Payer.shared,
            occurredOn: now,
            user1ShareBps: 5000,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'fund: does nothing (no call, no failure) until a fund is chosen',
      build: buildCubit,
      act: (cubit) async {
        cubit.typeChanged(AddTransactionType.fund);
        cubit.keyPressed('9');
        await cubit.submit();
      },
      verify: (cubit) {
        verifyNever(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        );
        final state = cubit.state as AddTransactionEditing;
        expect(state.submitting, isFalse);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'expense: does nothing until a category is chosen, even with an '
      'amount',
      build: buildCubit,
      act: (cubit) async {
        cubit.keyPressed('9');
        await cubit.submit();
      },
      verify: (cubit) {
        verifyNever(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        );
        final state = cubit.state as AddTransactionEditing;
        expect(state.submitting, isFalse);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'does nothing while the amount is zero',
      build: buildCubit,
      act: (cubit) async {
        cubit.selectCategory('c1');
        await cubit.submit();
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.submitting, isFalse);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'a source item id from the prefill is forwarded on submit',
      build: () => buildCubit(
        prefill: const AddTransactionPrefill(
          amountMinor: 1500,
          note: 'Tiles',
          sourceItemId: 'item-1',
        ),
      ),
      act: (cubit) {
        cubit.selectCategory('c1');
        return cubit.submit();
      },
      verify: (_) {
        verify(
          () => addTransaction(
            amount: 1500,
            type: TransactionType.expense,
            categoryId: 'c1',
            fundId: null,
            paidBy: Payer.user1,
            occurredOn: now,
            note: 'Tiles',
            sourceItemId: 'item-1',
          ),
        ).called(1);
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'a FinanceFailure from the use case stays in editing with '
      'errorCode set and the input preserved',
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
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        ).thenThrow(const FinanceFailure('insufficient_funds'));
      },
      act: (cubit) {
        cubit.keyPressed('9');
        cubit.selectCategory('c1');
        return cubit.submit();
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.errorCode, 'insufficient_funds');
        expect(state.submitting, isFalse);
        // The amount and category the user entered are still there —
        // the whole point of not replacing this with a separate
        // failure state.
        expect(state.amountInput, '9');
        expect(state.categoryId, 'c1');
      },
    );

    blocTest<AddTransactionCubit, AddTransactionState>(
      'an unexpected exception from the use case sets errorCode "unknown"',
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
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        ).thenThrow(StateError('boom'));
      },
      act: (cubit) {
        cubit.keyPressed('9');
        cubit.selectCategory('c1');
        return cubit.submit();
      },
      verify: (cubit) {
        final state = cubit.state as AddTransactionEditing;
        expect(state.errorCode, 'unknown');
        expect(state.submitting, isFalse);
      },
    );

    test('clearError resets errorCode back to null', () async {
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenThrow(const FinanceFailure('insufficient_funds'));
      final cubit = buildCubit();
      cubit.keyPressed('9');
      cubit.selectCategory('c1');
      await cubit.submit();
      expect((cubit.state as AddTransactionEditing).errorCode, isNotNull);

      cubit.clearError();

      final state = cubit.state as AddTransactionEditing;
      expect(state.errorCode, isNull);
      // Clearing again (nothing to clear) is a no-op, not a crash or a
      // spurious extra emission.
      cubit.clearError();
      expect(cubit.state, state);
    });

    test('a submit that never resolves times out into errorCode "timeout" '
        'instead of leaving the sheet submitting forever', () async {
      AddTransactionCubit.submitTimeout = const Duration(milliseconds: 20);
      final completer = Completer<Transaction>();
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenAnswer((_) => completer.future);
      final cubit = buildCubit();
      cubit.keyPressed('9');
      cubit.selectCategory('c1');

      await cubit.submit();

      final state = cubit.state as AddTransactionEditing;
      expect(state.errorCode, 'timeout');
      expect(state.submitting, isFalse);
    });
  });

  test('prefill seeds amountInput, note and categoryId', () {
    final cubit = buildCubit(
      prefill: const AddTransactionPrefill(
        amountMinor: 1550,
        note: 'Tiles',
        sourceItemId: 'item-1',
        categoryId: 'c1',
      ),
    );
    final state = cubit.state as AddTransactionEditing;
    expect(state.amountInput, '15,50');
    expect(state.note, 'Tiles');
    expect(state.categoryId, 'c1');
  });

  test('a null amountMinor prefill leaves the amount empty (fund '
      'deposit/withdraw open with no amount typed yet)', () {
    final cubit = buildCubit(
      prefill: const AddTransactionPrefill(
        fundId: 'f1',
        initialType: AddTransactionType.fund,
      ),
    );
    final state = cubit.state as AddTransactionEditing;
    expect(state.amountInput, '');
    expect(state.type, AddTransactionType.fund);
    expect(state.fundId, 'f1');
  });

  group('withdraw prefill (fixedType pinned)', () {
    test('locks the type and typeChanged is a no-op', () {
      final cubit = buildCubit(
        prefill: const AddTransactionPrefill(
          fundId: 'f1',
          initialType: AddTransactionType.fund,
          fixedType: TransactionType.fundWithdrawal,
        ),
      );
      expect(cubit.typeLocked, isTrue);

      cubit.typeChanged(AddTransactionType.expense);

      final state = cubit.state as AddTransactionEditing;
      expect(state.type, AddTransactionType.fund);
    });

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submits TransactionType.fundWithdrawal, not fundDeposit',
      build: () => buildCubit(
        prefill: const AddTransactionPrefill(
          fundId: 'f1',
          initialType: AddTransactionType.fund,
          fixedType: TransactionType.fundWithdrawal,
        ),
      ),
      setUp: () {
        when(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        ).thenAnswer((_) async => _transaction());
      },
      act: (cubit) {
        cubit.keyPressed('9');
        return cubit.submit();
      },
      verify: (_) {
        verify(
          () => addTransaction(
            amount: 900,
            type: TransactionType.fundWithdrawal,
            categoryId: null,
            fundId: 'f1',
            paidBy: Payer.shared,
            occurredOn: now,
            user1ShareBps: 5000,
            note: null,
            sourceItemId: null,
          ),
        ).called(1);
      },
    );

    test('isWithdrawal is true, and start() loads fundBalance from '
        'WatchFundUseCase', () async {
      when(() => watchFund('f1')).thenAnswer(
        (_) => Stream.value(
          const Fund(id: 'f1', name: 'Holiday', icon: '✈️', balance: 5000),
        ),
      );
      final cubit = buildCubit(
        prefill: const AddTransactionPrefill(
          fundId: 'f1',
          initialType: AddTransactionType.fund,
          fixedType: TransactionType.fundWithdrawal,
        ),
      );
      expect(cubit.isWithdrawal, isTrue);
      expect((cubit.state as AddTransactionEditing).fundBalance, isNull);

      cubit.start();
      await pumpEventQueue();

      expect((cubit.state as AddTransactionEditing).fundBalance, 5000);
    });
  });

  group('editing an existing transaction', () {
    final existing = _transaction(id: 't9');

    test('.existing() seeds every field and pins the type', () {
      final cubit = buildCubit(
        prefill: AddTransactionPrefill.existing(existing),
      );
      final state = cubit.state as AddTransactionEditing;
      expect(state.amountInput, '64,30');
      expect(state.categoryId, 'c1');
      expect(state.payer, Payer.user1);
      expect(state.date, existing.occurredOn);
      expect(cubit.isEditing, isTrue);
      expect(cubit.typeLocked, isTrue);
    });

    blocTest<AddTransactionCubit, AddTransactionState>(
      'submit calls updateTransaction (not addTransaction) and ends in '
      'saved(...) with the edited amount',
      build: () =>
          buildCubit(prefill: AddTransactionPrefill.existing(existing)),
      setUp: () {
        when(
          () => updateTransaction(
            any(),
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            clearCategory: any(named: 'clearCategory'),
            fundId: any(named: 'fundId'),
            clearFund: any(named: 'clearFund'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            clearNote: any(named: 'clearNote'),
          ),
        ).thenAnswer((_) async {});
      },
      act: (cubit) {
        cubit.keyPressed('backspace');
        cubit.keyPressed('backspace');
        cubit.keyPressed('0');
        cubit.keyPressed('0');
        return cubit.submit();
      },
      verify: (cubit) {
        verify(
          () => updateTransaction(
            't9',
            amount: 6400,
            type: TransactionType.expense,
            categoryId: 'c1',
            clearCategory: false,
            fundId: null,
            clearFund: true,
            paidBy: Payer.user1,
            occurredOn: existing.occurredOn,
            user1ShareBps: 5000,
            note: null,
            clearNote: true,
          ),
        ).called(1);
        verifyNever(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
          ),
        );
        expect(
          cubit.state,
          AddTransactionState.saved(
            existing.copyWith(amount: 6400, note: null),
          ),
        );
      },
    );
  });

  group('receipts', () {
    Future<void> fillAndSubmit(AddTransactionCubit cubit) async {
      cubit.keyPressed('6');
      cubit.selectCategory('c1');
      await cubit.submit();
    }

    void stubAdd() {
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenAnswer((_) async => _transaction(id: 'saved'));
    }

    void stubAddAttachment() {
      when(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      ).thenAnswer(
        (_) async => const Attachment(
          id: 'a1',
          parentType: AttachmentParent.transaction,
          parentId: 'saved',
          width: 1,
          height: 1,
          position: 0,
        ),
      );
    }

    setUpAll(() {
      registerFallbackValue(XFile('x'));
    });

    test('addReceipt stages locally on a new transaction and only attaches on Save', () async {
      stubAdd();
      stubAddAttachment();
      final cubit = buildCubit();

      await cubit.addReceipt(fromCamera: true);

      final editing = cubit.state as AddTransactionEditing;
      expect(editing.receipts, hasLength(1));
      final String tempPath = editing.receipts.single.localPath!;
      expect(File(tempPath).existsSync(), isTrue);
      expect(
        (await cubit.receiptFile(editing.receipts.single))?.path,
        tempPath,
      );
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
      verifyNever(
        () => attachments.addFromPicker(
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );

      await fillAndSubmit(cubit);
      await cubit.close();

      verify(
        () => attachments.addFromFile(
          'saved',
          any(that: isA<XFile>().having((f) => f.path, 'path', tempPath)),
          fromCamera: true,
          parentType: AttachmentParent.transaction,
        ),
      ).called(1);
      expect(File(tempPath).existsSync(), isFalse);
      verifyNever(() => attachments.removeAllForTransaction(any()));
    });

    test('dismissing an unsaved new transaction never inserts attachments and deletes temp files', () async {
      final cubit = buildCubit();

      await cubit.addReceipt(fromCamera: false);
      await cubit.scanReceipt(fromCamera: true);
      final editing = cubit.state as AddTransactionEditing;
      expect(editing.receipts, hasLength(2));
      final List<String> paths = [
        for (final Attachment a in editing.receipts) a.localPath!,
      ];
      for (final String path in paths) {
        expect(File(path).existsSync(), isTrue);
      }

      await cubit.close();

      for (final String path in paths) {
        expect(File(path).existsSync(), isFalse);
      }
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
      verifyNever(() => attachments.removeAllForTransaction(any()));
    });

    test(
      'removing a staged receipt drops it from state and deletes its temp file',
      () async {
        final cubit = buildCubit();

        await cubit.addReceipt(fromCamera: true);
        final Attachment staged =
            (cubit.state as AddTransactionEditing).receipts.single;
        final String path = staged.localPath!;
        expect(File(path).existsSync(), isTrue);

        await cubit.removeReceipt(staged.id);

        expect((cubit.state as AddTransactionEditing).receipts, isEmpty);
        expect(File(path).existsSync(), isFalse);
        verifyNever(() => attachments.remove(any()));
        await cubit.close();
      },
    );

    test('if saving succeeds but attaching a staged photo fails, the expense stays and receiptAttachFailed is true', () async {
      stubAdd();
      when(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      ).thenThrow(StateError('disk full'));
      final cubit = buildCubit();

      await cubit.addReceipt(fromCamera: true);
      final String tempPath =
          (cubit.state as AddTransactionEditing).receipts.single.localPath!;

      await fillAndSubmit(cubit);

      expect(
        cubit.state,
        AddTransactionState.saved(
          _transaction(id: 'saved'),
          receiptAttachFailed: true,
        ),
      );
      expect(File(tempPath).existsSync(), isFalse);
      await cubit.close();
    });

    test('editing attaches immediately to the transaction, deletes temp file, and never discards', () async {
      stubAddAttachment();
      final existing = _transaction(id: 't9');
      final cubit = buildCubit(
        prefill: AddTransactionPrefill.existing(existing),
      );
      expect(cubit.receiptParentId, 't9');

      await cubit.addReceipt(fromCamera: true);

      final captured = verify(
        () => attachments.addFromFile(
          't9',
          captureAny(),
          fromCamera: true,
          parentType: AttachmentParent.transaction,
        ),
      ).captured;
      final XFile picked = captured.single as XFile;
      expect(File(picked.path).existsSync(), isFalse);

      await cubit.close();
      verifyNever(() => attachments.removeAllForTransaction(any()));
    });

    test('closing while addReceipt picker is in flight deletes temp file and never inserts', () async {
      final completer = Completer<XFile?>();
      final pausedPicker = _CompleterPhotoPicker(completer);
      final File tempFile = await _createTempFile('add_receipt_closed');
      final cubit = buildCubit(photoPicker: pausedPicker);

      final Future<void> pending = cubit.addReceipt(fromCamera: true);
      await cubit.close();
      completer.complete(XFile(tempFile.path));
      await pending;

      expect(tempFile.existsSync(), isFalse);
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
    });
  });

  group('receipt scan', () {
    setUp(() {
      when(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      ).thenAnswer(
        (_) async => const Attachment(
          id: 'a1',
          parentType: AttachmentParent.transaction,
          parentId: 'p',
          width: 1,
          height: 1,
          position: 0,
        ),
      );
    });

    setUpAll(() {
      registerFallbackValue(XFile('x'));
    });

    test('fills the amount and date and stages the photo until save', () async {
      when(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      ).thenAnswer((_) async => _transaction(id: 'saved-scan'));
      recognizer.lines = const [
        RecognizedLine('KONZUM'),
        RecognizedLine('ZA PLATITI 12,50 EUR'),
        RecognizedLine('02.03.2026 10:15'),
      ];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);

      final s = cubit.state as AddTransactionEditing;
      expect(s.amountInput, '12,50');
      expect(s.date, DateTime(2026, 3, 2));
      expect(s.scanning, isFalse);
      expect(s.scanFill!.amount, isTrue);
      expect(s.scanFill!.date, isTrue);
      expect(picker.lastForScan, isTrue);
      expect(cubit.isDirty, isTrue);
      expect(s.receipts, hasLength(1));
      final String tempPath = s.receipts.single.localPath!;
      expect(File(tempPath).existsSync(), isTrue);
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );

      cubit.selectCategory('c1');
      await cubit.submit();
      verify(
        () => attachments.addFromFile(
          'saved-scan',
          any(that: isA<XFile>().having((f) => f.path, 'path', tempPath)),
          fromCamera: true,
          parentType: AttachmentParent.transaction,
        ),
      ).called(1);
      expect(File(tempPath).existsSync(), isFalse);
      await cubit.close();
    });

    test('no total: leaves the amount empty but stages the photo', () async {
      recognizer.lines = const [RecognizedLine('Hvala na posjetu')];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: false);

      final s = cubit.state as AddTransactionEditing;
      expect(s.amountInput, '');
      expect(s.scanFill!.amount, isFalse);
      expect(s.scanFill!.date, isFalse);
      expect(s.receipts, hasLength(1));
      final String tempPath = s.receipts.single.localPath!;
      expect(File(tempPath).existsSync(), isTrue);
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
      await cubit.close();
      expect(File(tempPath).existsSync(), isFalse);
    });

    test(
      'a recogniser failure still stages the photo and deletes on close',
      () async {
        recognizer.failNext();
        final cubit = buildCubit();

        await cubit.scanReceipt(fromCamera: false);

        final s = cubit.state as AddTransactionEditing;
        expect(s.amountInput, '');
        expect(s.scanFill!.amount, isFalse);
        expect(s.receipts, hasLength(1));
        final String tempPath = s.receipts.single.localPath!;
        expect(File(tempPath).existsSync(), isTrue);
        verifyNever(
          () => attachments.addFromFile(
            any(),
            any(),
            fromCamera: any(named: 'fromCamera'),
            parentType: any(named: 'parentType'),
          ),
        );
        await cubit.close();
        expect(File(tempPath).existsSync(), isFalse);
      },
    );

    test('closing while OCR is running never inserts an attachment and deletes temp file', () async {
      final ocrCompleter = Completer<List<RecognizedLine>>();
      final pausedRecognizer = _CompleterTextRecognizer(ocrCompleter);
      final cubit = buildCubit(textRecognizer: pausedRecognizer);

      final Future<void> scanning = cubit.scanReceipt(fromCamera: true);
      // Let pick() finish and recognize() start.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final String tempPath = pausedRecognizer.lastPath!;
      expect(File(tempPath).existsSync(), isTrue);
      expect((cubit.state as AddTransactionEditing).scanning, isTrue);

      await cubit.close();
      ocrCompleter.complete(const [RecognizedLine('TOTAL 12,50')]);
      await scanning;

      expect(File(tempPath).existsSync(), isFalse);
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
    });

    test('submit is ignored while a scan is running', () async {
      final ocrCompleter = Completer<List<RecognizedLine>>();
      final pausedRecognizer = _CompleterTextRecognizer(ocrCompleter);
      final cubit = buildCubit(textRecognizer: pausedRecognizer);
      cubit.keyPressed('9');
      cubit.selectCategory('c1');

      final Future<void> scanning = cubit.scanReceipt(fromCamera: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((cubit.state as AddTransactionEditing).scanning, isTrue);

      await cubit.submit();
      verifyNever(
        () => addTransaction(
          amount: any(named: 'amount'),
          type: any(named: 'type'),
          categoryId: any(named: 'categoryId'),
          fundId: any(named: 'fundId'),
          paidBy: any(named: 'paidBy'),
          occurredOn: any(named: 'occurredOn'),
          user1ShareBps: any(named: 'user1ShareBps'),
          note: any(named: 'note'),
          sourceItemId: any(named: 'sourceItemId'),
        ),
      );

      await cubit.close();
      ocrCompleter.complete(const []);
      await scanning;
    });

    test(
      'concurrent scanReceipt while picker is open only picks once',
      () async {
        final pickCompleter = Completer<XFile?>();
        final countingPicker = _CountingCompleterPhotoPicker(pickCompleter);
        final cubit = buildCubit(photoPicker: countingPicker);

        final Future<void> first = cubit.scanReceipt(fromCamera: true);
        final Future<void> second = cubit.scanReceipt(fromCamera: true);
        expect(countingPicker.calls, 1);

        pickCompleter.complete(null);
        await Future.wait([first, second]);
        expect(countingPicker.calls, 1);
        await cubit.close();
      },
    );

    test('scanReceipt catches picker error and emits errorCode instead of throwing', () async {
      final cubit = buildCubit(photoPicker: _ThrowingPhotoPicker());

      await cubit.scanReceipt(fromCamera: true);

      final s = cubit.state as AddTransactionEditing;
      expect(s.scanning, isFalse);
      expect(s.errorCode, 'unknown');
      await cubit.close();
    });

    test(
      'addReceipt catches picker error and emits errorCode instead of throwing',
      () async {
        final cubit = buildCubit(photoPicker: _ThrowingPhotoPicker());

        await cubit.addReceipt(fromCamera: true);

        final s = cubit.state as AddTransactionEditing;
        expect(s.errorCode, 'unknown');
        await cubit.close();
      },
    );

    test('switching to Income while OCR runs drops scan result, clears banner, and deletes temp file', () async {
      final ocrCompleter = Completer<List<RecognizedLine>>();
      final pausedRecognizer = _CompleterTextRecognizer(ocrCompleter);
      final cubit = buildCubit(textRecognizer: pausedRecognizer);

      final Future<void> scanning = cubit.scanReceipt(fromCamera: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final String tempPath = pausedRecognizer.lastPath!;
      expect((cubit.state as AddTransactionEditing).scanning, isTrue);

      cubit.typeChanged(AddTransactionType.income);
      expect((cubit.state as AddTransactionEditing).scanning, isFalse);
      expect((cubit.state as AddTransactionEditing).scanFill, isNull);

      ocrCompleter.complete(const [
        RecognizedLine('ZA PLATITI 99,00 EUR'),
        RecognizedLine('01.02.2026'),
      ]);
      await scanning;

      final s = cubit.state as AddTransactionEditing;
      expect(s.type, AddTransactionType.income);
      expect(s.amountInput, '');
      expect(s.scanFill, isNull);
      expect(s.receipts, isEmpty);
      expect(File(tempPath).existsSync(), isFalse);
      await cubit.close();
    });

    test('switching to Fund after a scan clears scanFill', () async {
      recognizer.lines = const [RecognizedLine('TOTAL 12,50')];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);
      expect((cubit.state as AddTransactionEditing).scanFill, isNotNull);

      cubit.typeChanged(AddTransactionType.fund);
      expect((cubit.state as AddTransactionEditing).scanFill, isNull);
      await cubit.close();
    });

    test('cancelling the picker changes nothing', () async {
      picker.cancelNext();
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);

      final s = cubit.state as AddTransactionEditing;
      expect(s.scanFill, isNull);
      expect(s.scanning, isFalse);
      expect(cubit.isDirty, isFalse);
      verifyNever(
        () => attachments.addFromFile(
          any(),
          any(),
          fromCamera: any(named: 'fromCamera'),
          parentType: any(named: 'parentType'),
        ),
      );
      await cubit.close();
    });

    test('rescales a euro total for a currency without decimals', () async {
      current.set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'JPY',
        user1Id: 'u1',
      );
      recognizer.lines = const [RecognizedLine('TOTAL 1.234,00')];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);

      expect((cubit.state as AddTransactionEditing).amountInput, '1234');
      await cubit.close();
    });

    test('parses a 3-decimal KWD receipt total without 1000x blowup', () async {
      current.set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'KWD',
        user1Id: 'u1',
      );
      recognizer.lines = const [RecognizedLine('TOTAL 12.500')];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);

      expect((cubit.state as AddTransactionEditing).amountInput, '12,500');
      await cubit.close();
    });

    test('each scan gets a new serial', () async {
      recognizer.lines = const [RecognizedLine('TOTAL 5,00')];
      final cubit = buildCubit();

      await cubit.scanReceipt(fromCamera: true);
      final int first = (cubit.state as AddTransactionEditing).scanFill!.serial;
      await cubit.scanReceipt(fromCamera: true);

      expect(
        (cubit.state as AddTransactionEditing).scanFill!.serial,
        isNot(first),
      );
      await cubit.close();
    });

    test('the monthly budget preview follows a scanned amount', () async {
      current.updateMonthlyBudgetCents(10000);
      when(() => watchCategories()).thenAnswer(
        (_) => Stream.value(const [
          Category(
            id: 'c1',
            name: 'Groceries',
            icon: 'cart',
            color: '#4A6B5D',
            kind: CategoryKind.expense,
          ),
        ]),
      );
      when(() => watchFunds()).thenAnswer((_) => Stream.value(const <Fund>[]));
      when(() => watchTransactions(from: any(named: 'from')))
          .thenAnswer((_) => Stream.value(const []));
      recognizer.lines = const [RecognizedLine('ZA PLATITI 40,00')];
      final cubit = buildCubit()..start();
      await Future<void>.delayed(Duration.zero);

      await cubit.scanReceipt(fromCamera: true);

      final s = cubit.state as AddTransactionEditing;
      expect(s.budgetPreview!.projectedSpent, 4000);
      expect(s.budgetPreview!.hasTypedAmount, isTrue);
      await cubit.close();
    });

    group('analytics', () {
      late List<AnalyticsRecord> records;

      void stubAddTxn() {
        when(
          () => addTransaction(
            amount: any(named: 'amount'),
            type: any(named: 'type'),
            categoryId: any(named: 'categoryId'),
            fundId: any(named: 'fundId'),
            paidBy: any(named: 'paidBy'),
            occurredOn: any(named: 'occurredOn'),
            user1ShareBps: any(named: 'user1ShareBps'),
            note: any(named: 'note'),
            sourceItemId: any(named: 'sourceItemId'),
            repeat: any(named: 'repeat'),
          ),
        ).thenAnswer((_) async => _transaction(id: 'saved-scan'));
      }

      setUp(() {
        records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
      });

      tearDown(() {
        Analytics.debugRecorder = null;
      });

      test('cancelled picker records nothing', () async {
        picker.cancelNext();
        final cubit = buildCubit();

        await cubit.scanReceipt(fromCamera: true);

        expect(records, isEmpty);
        await cubit.close();
      });

      test('found scan records scan.started, scan.finished(found), and scan.applied', () async {
        stubAddTxn();
        recognizer.lines = const [
          RecognizedLine('KONZUM'),
          RecognizedLine('ZA PLATITI 12,50 EUR'),
          RecognizedLine('02.03.2026 10:15'),
        ];
        final cubit = buildCubit();

        await cubit.scanReceipt(fromCamera: true);
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanStarted,
              )
              .props,
          <String, Object?>{'kind': 'receipt', 'source': 'camera'},
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
              )
              .props,
          <String, Object?>{'kind': 'receipt', 'outcome': 'found'},
        );

        cubit.selectCategory('c1');
        await cubit.submit();
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
              )
              .props,
          <String, Object?>{
            'kind': 'receipt',
            'amountEdited': false,
            'dateEdited': false,
          },
        );
        await cubit.close();
      });

      test(
        'editing scanned amount and date marks amountEdited and dateEdited',
        () async {
          stubAddTxn();
          recognizer.lines = const [
            RecognizedLine('ZA PLATITI 12,50 EUR'),
            RecognizedLine('02.03.2026 10:15'),
          ];
          final cubit = buildCubit();

          await cubit.scanReceipt(fromCamera: false);
          cubit.keyPressed('clear');
          cubit.keyPressed('2');
          cubit.keyPressed('0');
          cubit.selectDate(DateTime(2026, 3, 5));
          cubit.selectCategory('c1');
          await cubit.submit();

          expect(
            records
                .singleWhere(
                  (AnalyticsRecord r) => r.type == AnalyticsEvent.scanStarted,
                )
                .props,
            <String, Object?>{'kind': 'receipt', 'source': 'gallery'},
          );
          expect(
            records
                .singleWhere(
                  (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
                )
                .props,
            <String, Object?>{
              'kind': 'receipt',
              'amountEdited': true,
              'dateEdited': true,
            },
          );
          await cubit.close();
        },
      );

      test('partial, none, and failed scans record matching outcomes and none never records scan.applied', () async {
        stubAddTxn();
        final cubit = buildCubit();

        recognizer.lines = const [RecognizedLine('ZA PLATITI 12,50 EUR')];
        await cubit.scanReceipt(fromCamera: true);
        expect(
          records
              .lastWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
              )
              .props,
          <String, Object?>{'kind': 'receipt', 'outcome': 'partial'},
        );

        records.clear();
        recognizer.failNext();
        await cubit.scanReceipt(fromCamera: false);
        expect(
          records
              .lastWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
              )
              .props,
          <String, Object?>{'kind': 'receipt', 'outcome': 'failed'},
        );

        records.clear();
        recognizer.lines = const [RecognizedLine('Hvala na posjetu')];
        await cubit.scanReceipt(fromCamera: false);
        expect(
          records
              .lastWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
              )
              .props,
          <String, Object?>{'kind': 'receipt', 'outcome': 'none'},
        );

        // Saving after a scan that filled nothing does not emit scan.applied.
        cubit.keyPressed('5');
        cubit.selectCategory('c1');
        await cubit.submit();
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
          ),
          isEmpty,
        );
        await cubit.close();
      });
    });
  });

  group('amount entry keys', () {
    test("a leading ',' reads as '0,'", () async {
      final cubit = buildCubit();
      cubit.keyPressed(',');
      cubit.keyPressed('5');
      expect((cubit.state as AddTransactionEditing).amountInput, '0,5');
      await cubit.close();
    });

    test("'clear' empties the amount", () async {
      final cubit = buildCubit();
      cubit.keyPressed('1');
      cubit.keyPressed('2');
      cubit.keyPressed('clear');
      expect((cubit.state as AddTransactionEditing).amountInput, '');
      await cubit.close();
    });

    test('a 0-decimal currency ignores the decimal key', () async {
      current.set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'JPY',
        user1Id: 'u1',
      );
      final cubit = buildCubit();
      cubit.keyPressed(',');
      cubit.keyPressed('5');
      cubit.keyPressed(',');
      expect((cubit.state as AddTransactionEditing).amountInput, '5');
      await cubit.close();
    });
  });

  group('defaults', () {
    const groceries = Category(
      id: 'c1',
      name: 'Groceries',
      icon: 'cart',
      color: '#FF8A65',
      kind: CategoryKind.expense,
    );
    const rent = Category(
      id: 'c2',
      name: 'Rent',
      icon: 'home',
      color: '#FF8A65',
      kind: CategoryKind.expense,
    );
    const settle = Category(
      id: 'c3',
      name: 'Settle up',
      icon: 'wallet',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    const salary = Category(
      id: 'c4',
      name: 'Salary',
      icon: 'cash',
      color: '#4A6B5D',
      kind: CategoryKind.income,
    );

    Transaction used(String categoryId, DateTime at, {TransactionType? type}) =>
        Transaction(
          id: 't$categoryId',
          amount: 100,
          type: type ?? TransactionType.expense,
          categoryId: categoryId,
          paidBy: Payer.user1,
          occurredOn: at,
          createdBy: 'u1',
          updatedAt: at,
        );

    void stub({
      List<Category> categories = const [],
      List<Fund> funds = const [],
      List<Transaction> txns = const [],
    }) {
      when(() => watchCategories()).thenAnswer((_) => Stream.value(categories));
      when(() => watchFunds()).thenAnswer((_) => Stream.value(funds));
      when(() => watchTransactions(from: any(named: 'from')))
          .thenAnswer((_) => Stream.value(txns));
    }

    Future<AddTransactionEditing> started(AddTransactionCubit cubit) async {
      cubit.start();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      return cubit.state as AddTransactionEditing;
    }

    test('picks the category of the most recent transaction', () async {
      stub(
        categories: [groceries, rent],
        txns: [
          used('c1', DateTime.utc(2026, 3, 1)),
          used('c2', DateTime.utc(2026, 3, 10)),
        ],
      );
      final cubit = buildCubit();
      expect((await started(cubit)).categoryId, 'c2');
      await cubit.close();
    });

    test('falls back to the first category, never the system one', () async {
      stub(categories: [settle, groceries, rent]);
      final cubit = buildCubit();
      expect((await started(cubit)).categoryId, 'c1');
      await cubit.close();
    });

    test('switching to income picks an income category', () async {
      stub(categories: [groceries, salary]);
      final cubit = buildCubit();
      await started(cubit);
      cubit.typeChanged(AddTransactionType.income);
      expect((cubit.state as AddTransactionEditing).categoryId, 'c4');
      await cubit.close();
    });

    test('a lone fund is preselected, several are not', () async {
      const fund = Fund(id: 'f1', name: 'Holiday', icon: 'plane');
      stub(funds: [fund]);
      final one = buildCubit(
        prefill: const AddTransactionPrefill(
          initialType: AddTransactionType.fund,
        ),
      );
      expect((await started(one)).fundId, 'f1');
      await one.close();

      stub(
        funds: [
          fund,
          fund.copyWith(id: 'f2', name: 'Car'),
        ],
      );
      final two = buildCubit(
        prefill: const AddTransactionPrefill(
          initialType: AddTransactionType.fund,
        ),
      );
      expect((await started(two)).fundId, isNull);
      await two.close();
    });

    test('keeps a prefilled category and never defaults an edit', () async {
      stub(categories: [groceries, rent]);
      final prefilled = buildCubit(
        prefill: const AddTransactionPrefill(categoryId: 'c2'),
      );
      expect((await started(prefilled)).categoryId, 'c2');
      await prefilled.close();

      final editing = buildCubit(
        prefill: AddTransactionPrefill.existing(
          _transaction().copyWith(categoryId: null),
        ),
      );
      expect((await started(editing)).categoryId, isNull);
      await editing.close();
    });
  });

  group('delete', () {
    test('deletes the edited transaction and emits deleted', () async {
      when(() => deleteTransaction('t9')).thenAnswer((_) async {});
      final cubit = buildCubit(
        prefill: AddTransactionPrefill.existing(_transaction(id: 't9')),
      );

      await cubit.delete();

      verify(() => deleteTransaction('t9')).called(1);
      expect(cubit.state, isA<AddTransactionDeleted>());
      await cubit.close();
    });

    test('a failure keeps the sheet open with an error code', () async {
      when(() => deleteTransaction(any()))
          .thenAnswer((_) async => throw const FinanceFailure('unknown'));
      final cubit = buildCubit(
        prefill: AddTransactionPrefill.existing(_transaction()),
      );

      await cubit.delete();

      final state = cubit.state as AddTransactionEditing;
      expect(state.submitting, isFalse);
      expect(state.errorCode, 'unknown');
      await cubit.close();
    });

    test('does nothing when creating', () async {
      final cubit = buildCubit();
      await cubit.delete();
      verifyNever(() => deleteTransaction(any()));
      await cubit.close();
    });
  });

  group('monthly budget preview', () {
    const Category groceries = Category(
      id: 'c1',
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );

    test('computes live preview for current-month expenses and hides for '
        'other months, non-expenses, or when unset', () async {
      current.updateMonthlyBudgetCents(10000); // €100
      when(() => watchCategories())
          .thenAnswer((_) => Stream.value([groceries]));
      when(() => watchFunds()).thenAnswer((_) => Stream.value(const <Fund>[]));
      when(() => watchTransactions(from: any(named: 'from'))).thenAnswer(
        (_) => Stream.value([
          _transaction(id: 't1')
              .copyWith(amount: 3000, occurredOn: DateTime.utc(2026, 3, 5)),
          _transaction(id: 'prev')
              .copyWith(amount: 9000, occurredOn: DateTime.utc(2026, 2, 20)),
        ]),
      );

      final cubit = buildCubit()..start();
      await Future<void>.delayed(Duration.zero);

      AddTransactionEditing editing() => cubit.state as AddTransactionEditing;
      expect(
        editing().budgetPreview,
        const MonthlyBudgetPreview(
          limit: 10000,
          projectedSpent: 3000,
          hasTypedAmount: false,
        ),
      );

      // Typing €50 pushes projected to €80 (80% -> warning).
      cubit.keyPressed('5');
      cubit.keyPressed('0');
      expect(
        editing().budgetPreview,
        const MonthlyBudgetPreview(
          limit: 10000,
          projectedSpent: 8000,
          hasTypedAmount: true,
        ),
      );
      expect(editing().budgetPreview!.tone, MonthlyBudgetTone.warning);

      // Picking a date in another month hides the preview.
      cubit.selectDate(DateTime(2026, 2, 28));
      expect(editing().budgetPreview, isNull);

      // Returning to current month restores it.
      cubit.selectDate(DateTime(2026, 3, 20));
      expect(editing().budgetPreview, isNotNull);

      // Switching to income hides it.
      cubit.typeChanged(AddTransactionType.income);
      expect(editing().budgetPreview, isNull);

      // Clearing the limit hides it even for expenses.
      cubit.typeChanged(AddTransactionType.expense);
      expect(editing().budgetPreview, isNotNull);
      current.updateMonthlyBudgetCents(null);
      expect(editing().budgetPreview, isNull);

      await cubit.close();
    });

    test('editing an existing expense in the current month does not double '
        'count its stored amount', () async {
      current.updateMonthlyBudgetCents(10000); // €100
      final Transaction t1 = _transaction(id: 't1')
          .copyWith(amount: 4000, occurredOn: DateTime.utc(2026, 3, 5));
      final Transaction t2 = _transaction(id: 't2')
          .copyWith(amount: 2000, occurredOn: DateTime.utc(2026, 3, 10));
      when(() => watchCategories())
          .thenAnswer((_) => Stream.value([groceries]));
      when(() => watchFunds()).thenAnswer((_) => Stream.value(const <Fund>[]));
      when(() => watchTransactions(from: any(named: 'from')))
          .thenAnswer((_) => Stream.value([t1, t2]));

      final cubit = buildCubit(prefill: AddTransactionPrefill.existing(t1))
        ..start();
      await Future<void>.delayed(Duration.zero);

      final state = cubit.state as AddTransactionEditing;
      // Base spend excludes t1 (€20), plus prefilled €40 = €60 (not €100).
      expect(
        state.budgetPreview,
        const MonthlyBudgetPreview(
          limit: 10000,
          projectedSpent: 6000,
          hasTypedAmount: true,
        ),
      );

      // Replacing €40 with €90 -> €20 + €90 = €110 (€10 over).
      cubit.keyPressed('clear');
      cubit.keyPressed('9');
      cubit.keyPressed('0');
      final updated = cubit.state as AddTransactionEditing;
      expect(updated.budgetPreview!.isOver, isTrue);
      expect(updated.budgetPreview!.overBy, 1000);

      await cubit.close();
    });

    group('category budget', () {
      const Category budgeted = Category(
        id: 'c1',
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
        monthlyBudgetMinor: 20000, // €200
      );
      const Category plain = Category(
        id: 'c2',
        name: 'Transport',
        icon: 'car',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );

      Transaction spend(String id, int amount, DateTime on, String cat) =>
          _transaction(id: id)
              .copyWith(amount: amount, occurredOn: on, categoryId: cat);

      void stub(List<Transaction> txns) {
        when(() => watchCategories())
            .thenAnswer((_) => Stream.value(<Category>[budgeted, plain]));
        when(() => watchFunds())
            .thenAnswer((_) => Stream.value(const <Fund>[]));
        when(() => watchTransactions(from: any(named: 'from')))
            .thenAnswer((_) => Stream.value(txns));
      }

      AddTransactionEditing editing(AddTransactionCubit c) =>
          c.state as AddTransactionEditing;

      test('the category line wins over the monthly limit and counts only '
          'this month and this category', () async {
        current.updateMonthlyBudgetCents(50000);
        stub(<Transaction>[
          spend('a', 8000, DateTime.utc(2026, 3, 5), 'c1'),
          spend('b', 7000, DateTime.utc(2026, 3, 6), 'c2'),
          spend('c', 9000, DateTime.utc(2026, 2, 27), 'c1'),
        ]);
        final cubit = buildCubit()..start();
        await Future<void>.delayed(Duration.zero);
        cubit.selectCategory('c1');

        expect(
          editing(cubit).budgetPreview,
          const MonthlyBudgetPreview(
            limit: 20000,
            projectedSpent: 8000,
            hasTypedAmount: false,
            categoryName: 'Groceries',
          ),
        );

        cubit.keyPressed('5');
        cubit.keyPressed('0');
        expect(editing(cubit).budgetPreview!.projectedSpent, 13000);
        expect(editing(cubit).budgetPreview!.remaining, 7000);
        expect(editing(cubit).budgetPreview!.hasTypedAmount, isTrue);
        await cubit.close();
      });

      test('over the category budget reports by how much', () async {
        stub(<Transaction>[spend('a', 8000, DateTime.utc(2026, 3, 5), 'c1')]);
        final cubit = buildCubit()..start();
        await Future<void>.delayed(Duration.zero);
        cubit.selectCategory('c1');
        for (final String k in '150'.split('')) {
          cubit.keyPressed(k);
        }
        final MonthlyBudgetPreview p = editing(cubit).budgetPreview!;
        expect(p.isOver, isTrue);
        expect(p.overBy, 3000);
        expect(p.tone, MonthlyBudgetTone.over);
        await cubit.close();
      });

      test('an unbudgeted category falls back to the monthly limit, and to '
          'no line without one', () async {
        current.updateMonthlyBudgetCents(50000);
        stub(<Transaction>[spend('a', 8000, DateTime.utc(2026, 3, 5), 'c1')]);
        final cubit = buildCubit()..start();
        await Future<void>.delayed(Duration.zero);

        cubit.selectCategory('c2');
        expect(editing(cubit).budgetPreview!.categoryName, isNull);
        expect(editing(cubit).budgetPreview!.limit, 50000);

        current.updateMonthlyBudgetCents(null);
        expect(editing(cubit).budgetPreview, isNull);

        cubit.selectCategory('c1');
        expect(editing(cubit).budgetPreview!.categoryName, 'Groceries');
        await cubit.close();
      });

      test('without Plus the category budget is ignored and the monthly limit '
          'shows instead; it comes back with Plus', () async {
        current.updateMonthlyBudgetCents(50000);
        stub(<Transaction>[spend('a', 8000, DateTime.utc(2026, 3, 5), 'c1')]);
        plus.debugGrant = false;
        final cubit = buildCubit()..start();
        await Future<void>.delayed(Duration.zero);
        cubit.selectCategory('c1');

        expect(editing(cubit).budgetPreview!.categoryName, isNull);
        expect(editing(cubit).budgetPreview!.limit, 50000);

        plus.debugGrant = true;
        expect(editing(cubit).budgetPreview!.categoryName, 'Groceries');
        expect(editing(cubit).budgetPreview!.limit, 20000);
        await cubit.close();
      });

      test('no line for another month or for income', () async {
        stub(<Transaction>[spend('a', 8000, DateTime.utc(2026, 3, 5), 'c1')]);
        final cubit = buildCubit()..start();
        await Future<void>.delayed(Duration.zero);
        cubit.selectCategory('c1');
        expect(editing(cubit).budgetPreview, isNotNull);

        cubit.selectDate(DateTime(2026, 2, 28));
        expect(editing(cubit).budgetPreview, isNull);
        cubit.selectDate(DateTime(2026, 3, 20));
        expect(editing(cubit).budgetPreview, isNotNull);

        cubit.typeChanged(AddTransactionType.income);
        expect(editing(cubit).budgetPreview, isNull);
        await cubit.close();
      });

      test(
        'editing an expense does not count its own stored amount twice',
        () async {
          final Transaction mine = spend(
            'mine',
            5000,
            DateTime.utc(2026, 3, 5),
            'c1',
          );
          stub(<Transaction>[
            mine,
            spend('other', 8000, DateTime.utc(2026, 3, 6), 'c1'),
          ]);
          final cubit = buildCubit(
            prefill: AddTransactionPrefill.existing(mine),
          )..start();
          await Future<void>.delayed(Duration.zero);
          // 80 other + 50 prefilled = 130 of 200.
          expect(editing(cubit).budgetPreview!.projectedSpent, 13000);
          expect(editing(cubit).budgetPreview!.categoryName, 'Groceries');
          await cubit.close();
        },
      );
    });
  });
}

Future<File> _createTempFile(String prefix) async {
  final Directory dir = await Directory.systemTemp.createTemp('${prefix}_');
  final File file = File('${dir.path}/photo.jpg');
  await file.writeAsBytes(const <int>[1, 2, 3]);
  return file;
}

class _CompleterPhotoPicker implements PhotoPicker {
  _CompleterPhotoPicker(this.completer);

  final Completer<XFile?> completer;

  @override
  Future<XFile?> pick(ImageSource source, {bool forScan = false}) =>
      completer.future;
}

class _CountingCompleterPhotoPicker implements PhotoPicker {
  _CountingCompleterPhotoPicker(this.completer);

  final Completer<XFile?> completer;
  int calls = 0;

  @override
  Future<XFile?> pick(ImageSource source, {bool forScan = false}) {
    calls++;
    return completer.future;
  }
}

class _ThrowingPhotoPicker implements PhotoPicker {
  @override
  Future<XFile?> pick(ImageSource source, {bool forScan = false}) =>
      Future<XFile?>.error(StateError('camera denied'));
}

class _CompleterTextRecognizer implements TextRecognizer {
  _CompleterTextRecognizer(this.completer);

  final Completer<List<RecognizedLine>> completer;
  String? lastPath;

  @override
  Future<List<RecognizedLine>> recognize(String imagePath) {
    lastPath = imagePath;
    return completer.future;
  }

  @override
  Future<List<RecognizedLine>> recognizeList(String imagePath) =>
      recognize(imagePath);
}
