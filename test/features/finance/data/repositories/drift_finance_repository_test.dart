import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:twogether_app/features/finance/domain/finance_failure.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftFinanceRepository repository;
  final now = DateTime.utc(2026, 3, 15);

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    repository = DriftFinanceRepository(db, current, FixedClock(now));
  });

  tearDown(() async {
    await db.close();
  });

  group('categories', () {
    test('addCategory then watchCategories returns it', () async {
      final category = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );

      final categories = await repository.watchCategories().first;

      expect(categories, hasLength(1));
      expect(categories.single.id, category.id);
      expect(categories.single.name, 'Groceries');
      expect(categories.single.kind, CategoryKind.expense);
    });

    test('renameCategory overwrites the name', () async {
      final category = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );

      await repository.renameCategory(category.id, 'Food');

      final categories = await repository.watchCategories().first;
      expect(categories.single.name, 'Food');
    });

    test('deleteCategory throws category_in_use when a transaction '
        'references it, and succeeds once none do', () async {
      final category = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      final transaction = await repository.addTransaction(
        amount: 1000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.shared,
        occurredOn: now,
      );

      await expectLater(
        repository.deleteCategory(category.id),
        throwsA(
          isA<FinanceFailure>().having(
            (e) => e.code,
            'code',
            'category_in_use',
          ),
        ),
      );

      await repository.deleteTransaction(transaction.id);
      await repository.deleteCategory(category.id);

      expect(await repository.watchCategories().first, isEmpty);
    });

    test('deleteCategory throws category_in_use when only a recurring rule '
        'references it, and succeeds once the rule is gone', () async {
      final category = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      final rule = await repository.addRule(
        amount: 1000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: now,
      );

      await expectLater(
        repository.deleteCategory(category.id),
        throwsA(
          isA<FinanceFailure>().having(
            (e) => e.code,
            'code',
            'category_in_use',
          ),
        ),
      );

      await repository.deleteRule(rule.id);
      await repository.deleteCategory(category.id);

      expect(await repository.watchCategories().first, isEmpty);
    });
  });

  group('funds', () {
    test('createFund then watchFunds reports a zero balance', () async {
      await repository.createFund(
        name: 'Honeymoon',
        icon: '✈️',
        targetAmount: 200000,
      );

      final funds = await repository.watchFunds().first;

      expect(funds, hasLength(1));
      expect(funds.single.name, 'Honeymoon');
      expect(funds.single.targetAmount, 200000);
      expect(funds.single.balance, 0);
    });

    test(
      'watchFund and watchFunds report Σ deposits − Σ withdrawals',
      () async {
        final fund = await repository.createFund(name: 'Honeymoon', icon: '✈️');
        await repository.addTransaction(
          amount: 30000,
          type: TransactionType.fundDeposit,
          fundId: fund.id,
          paidBy: Payer.shared,
          occurredOn: now,
        );
        await repository.addTransaction(
          amount: 5000,
          type: TransactionType.fundWithdrawal,
          fundId: fund.id,
          paidBy: Payer.shared,
          occurredOn: now,
        );

        final watched = await repository.watchFund(fund.id).first;
        final all = await repository.watchFunds().first;

        expect(watched?.balance, 25000);
        expect(all.single.balance, 25000);
      },
    );

    test('updateFund overwrites fields; clearDeadline clears it', () async {
      final fund = await repository.createFund(
        name: 'Honeymoon',
        icon: '✈️',
        deadline: DateTime.utc(2026, 12, 1),
      );

      await repository.updateFund(fund.id, name: 'Trip', targetAmount: 50000);
      var updated = await repository.watchFund(fund.id).first;
      expect(updated?.name, 'Trip');
      expect(updated?.targetAmount, 50000);
      expect(updated?.deadline, DateTime(2026, 12, 1));

      await repository.updateFund(fund.id, clearDeadline: true);
      updated = await repository.watchFund(fund.id).first;
      expect(updated?.deadline, isNull);
      // Unrelated fields are left untouched.
      expect(updated?.name, 'Trip');
    });

    test('deleteFund throws fund_not_empty with a non-zero balance, succeeds '
        'once withdrawn back to zero', () async {
      final fund = await repository.createFund(name: 'Honeymoon', icon: '✈️');
      await repository.addTransaction(
        amount: 10000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: now,
      );

      await expectLater(
        repository.deleteFund(fund.id),
        throwsA(
          isA<FinanceFailure>().having((e) => e.code, 'code', 'fund_not_empty'),
        ),
      );

      await repository.addTransaction(
        amount: 10000,
        type: TransactionType.fundWithdrawal,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: now,
      );
      await repository.deleteFund(fund.id);

      expect(await repository.watchFund(fund.id).first, isNull);
    });

    test('deleteFund throws fund_in_use when a recurring rule references '
        'it, and succeeds once the rule is gone', () async {
      final fund = await repository.createFund(name: 'Honeymoon', icon: '✈️');
      final rule = await repository.addRule(
        amount: 1000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: now,
      );

      await expectLater(
        repository.deleteFund(fund.id),
        throwsA(
          isA<FinanceFailure>().having((e) => e.code, 'code', 'fund_in_use'),
        ),
      );

      await repository.deleteRule(rule.id);
      await repository.deleteFund(fund.id);

      expect(await repository.watchFund(fund.id).first, isNull);
    });

    test('addTransaction throws insufficient_funds when a withdrawal exceeds '
        'the balance', () async {
      final fund = await repository.createFund(name: 'Honeymoon', icon: '✈️');
      await repository.addTransaction(
        amount: 5000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: now,
      );

      await expectLater(
        repository.addTransaction(
          amount: 5001,
          type: TransactionType.fundWithdrawal,
          fundId: fund.id,
          paidBy: Payer.shared,
          occurredOn: now,
        ),
        throwsA(
          isA<FinanceFailure>().having(
            (e) => e.code,
            'code',
            'insufficient_funds',
          ),
        ),
      );
    });
  });

  group('transactions', () {
    test('watchTransactions filters by category, fund, paidBy and date '
        'range', () async {
      final t1 = await repository.addTransaction(
        amount: 1000,
        type: TransactionType.expense,
        categoryId: 'c1',
        paidBy: Payer.user1,
        occurredOn: DateTime.utc(2026, 1, 5),
      );
      final t2 = await repository.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        categoryId: 'c2',
        paidBy: Payer.user2,
        occurredOn: DateTime.utc(2026, 2, 5),
      );
      await repository.addTransaction(
        amount: 3000,
        type: TransactionType.fundDeposit,
        fundId: 'f1',
        paidBy: Payer.shared,
        occurredOn: DateTime.utc(2026, 2, 10),
      );

      final byCategory = await repository
          .watchTransactions(categoryId: 'c1')
          .first;
      expect(byCategory.map((t) => t.id), [t1.id]);

      final byFund = await repository.watchTransactions(fundId: 'f1').first;
      expect(byFund, hasLength(1));

      final byPaidBy = await repository
          .watchTransactions(paidBy: Payer.user2)
          .first;
      expect(byPaidBy.map((t) => t.id), [t2.id]);

      final byRange = await repository
          .watchTransactions(
            from: DateTime.utc(2026, 1, 1),
            to: DateTime.utc(2026, 1, 31),
          )
          .first;
      expect(byRange.map((t) => t.id), [t1.id]);
    });

    test('watchTransaction streams by id and null once soft-deleted', () async {
      final transaction = await repository.addTransaction(
        amount: 1500,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        occurredOn: now,
        note: 'Groceries',
      );

      final watched = await repository.watchTransaction(transaction.id).first;
      expect(watched?.amount, 1500);
      expect(watched?.note, 'Groceries');

      await repository.deleteTransaction(transaction.id);
      expect(await repository.watchTransaction(transaction.id).first, isNull);
    });

    test('updateTransaction overwrites fields; clearNote clears it', () async {
      final transaction = await repository.addTransaction(
        amount: 1500,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        occurredOn: now,
        note: 'Groceries',
      );

      await repository.updateTransaction(transaction.id, amount: 1800);
      var updated = await repository.watchTransaction(transaction.id).first;
      expect(updated?.amount, 1800);
      expect(updated?.note, 'Groceries');

      await repository.updateTransaction(transaction.id, clearNote: true);
      updated = await repository.watchTransaction(transaction.id).first;
      expect(updated?.note, isNull);
      expect(updated?.amount, 1800);
    });
  });

  group('watchMonthSummary', () {
    test('sums spend/income over the month, ignores fund movements, and '
        'signs settleUp from the current user\'s perspective', () async {
      await repository.addTransaction(
        amount: 6000,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: DateTime.utc(2026, 3, 5),
      );
      await repository.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        paidBy: Payer.user2,
        occurredOn: DateTime.utc(2026, 3, 10),
      );
      await repository.addTransaction(
        amount: 1000,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        occurredOn: DateTime.utc(2026, 3, 12),
      );
      await repository.addTransaction(
        amount: 50000,
        type: TransactionType.income,
        paidBy: Payer.shared,
        occurredOn: DateTime.utc(2026, 3, 1),
      );
      final fund = await repository.createFund(name: 'Honeymoon', icon: '✈️');
      await repository.addTransaction(
        amount: 9000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: DateTime.utc(2026, 3, 15),
      );
      // Outside the month: must not count.
      await repository.addTransaction(
        amount: 99999,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: DateTime.utc(2026, 4, 1),
      );

      final summary = await repository
          .watchMonthSummary(DateTime.utc(2026, 3))
          .first;

      expect(summary.spend, 9000);
      expect(summary.income, 50000);
      // diff = 6000 - 2000 = 4000; current user is user1 -> +2000.
      expect(summary.settleUp, 2000);
      expect(summary.rawDifference, 4000);

      current.set(
        partnershipId: 'p1',
        userId: 'u2',
        partnerId: 'u1',
        currency: 'EUR',
        user1Id: 'u1',
      );
      final fromUser2 = await repository
          .watchMonthSummary(DateTime.utc(2026, 3))
          .first;
      expect(fromUser2.settleUp, -2000);
      expect(fromUser2.rawDifference, -4000);
    });

    test('a settlement excludes from spend and closes the gap it was '
        'created for, and a smaller manual settlement only closes part '
        'of it', () async {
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

      // diff = 100,00 - 20,00 = 80,00 -> settleUp = +40,00 for user1.
      var summary = await repository.watchMonthSummary(now).first;
      expect(summary.settleUp, 4000);
      expect(summary.rawDifference, 8000);
      expect(summary.spend, 12000);

      // A partial manual settlement of 10,00 paid by the debtor (user2)
      // only closes a quarter of the 80,00 raw gap: 80,00 - 2*10,00 =
      // 60,00, so settleUp drops from 40,00 to 30,00, not to zero.
      await repository.addTransaction(
        amount: 1000,
        type: TransactionType.settlement,
        paidBy: Payer.user2,
        occurredOn: now,
      );
      summary = await repository.watchMonthSummary(now).first;
      expect(summary.settleUp, 3000);
      expect(summary.rawDifference, 6000);
      // Still 120,00: the settlement is a transfer, not spend.
      expect(summary.spend, 12000);

      // Settling the rest (30,00, the amount actually owed now) zeroes
      // the balance.
      await repository.addTransaction(
        amount: 3000,
        type: TransactionType.settlement,
        paidBy: Payer.user2,
        occurredOn: now,
      );
      summary = await repository.watchMonthSummary(now).first;
      expect(summary.settleUp, 0);
      expect(summary.rawDifference, 0);
      expect(summary.spend, 12000);
    });
  });

  group('watchMonthSummary month boundaries', () {
    Future<void> expenseOn(int amount, DateTime on) => repository
        .addTransaction(
          amount: amount,
          type: TransactionType.expense,
          paidBy: Payer.shared,
          occurredOn: on,
        )
        .then((_) {});

    Future<int> spend(int year, int month) async =>
        (await repository.watchMonthSummary(DateTime(year, month)).first).spend;

    test('first and last day belong to their own month only', () async {
      await expenseOn(1, DateTime(2026, 3, 1));
      await expenseOn(10, DateTime(2026, 3, 31));
      await expenseOn(100, DateTime(2026, 3, 31, 23, 30));
      await expenseOn(1000, DateTime(2026, 2, 28));
      await expenseOn(10000, DateTime(2026, 4, 1));

      expect(await spend(2026, 3), 111);
      expect(await spend(2026, 2), 1000);
      expect(await spend(2026, 4), 10000);
    });

    test('December to January', () async {
      await expenseOn(1, DateTime(2025, 12, 31));
      await expenseOn(10, DateTime(2026, 1, 1));
      await expenseOn(100, DateTime(2026, 1, 31));
      await expenseOn(1000, DateTime(2026, 2, 1));

      expect(await spend(2025, 12), 1);
      expect(await spend(2026, 1), 110);
      expect(await spend(2026, 2), 1000);
    });
  });

  group('date-only values are local midnight', () {
    test(
      'transactions, rules and funds normalise time-of-day and UTC',
      () async {
        final t = await repository.addTransaction(
          amount: 1,
          type: TransactionType.expense,
          paidBy: Payer.shared,
          occurredOn: DateTime(2026, 3, 5, 18, 45),
        );
        expect(t.occurredOn, DateTime(2026, 3, 5));
        expect(t.occurredOn.isUtc, isFalse);

        await repository.updateTransaction(
          t.id,
          occurredOn: DateTime.utc(2026, 3, 7),
        );
        final updated = await repository.watchTransaction(t.id).first;
        expect(updated!.occurredOn, DateTime(2026, 3, 7));

        final rule = await repository.addRule(
          amount: 1,
          type: TransactionType.expense,
          paidBy: Payer.shared,
          frequency: Frequency.monthly,
          nextRunOn: DateTime(2026, 4, 1, 9),
        );
        expect(rule.nextRunOn, DateTime(2026, 4, 1));

        final fund = await repository.createFund(
          name: 'f',
          icon: 'i',
          deadline: DateTime(2026, 12, 31, 23, 59),
        );
        expect(fund.deadline, DateTime(2026, 12, 31));
      },
    );

    test('materialized rows are local midnight with date-based ids', () async {
      await repository.addRule(
        amount: 1,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: DateTime(2026, 1, 31),
      );
      await repository.materializeDueRules(DateTime(2026, 3, 31));

      final rows = await repository.watchTransactions().first;
      expect(rows.map((r) => r.occurredOn).toSet(), {
        DateTime(2026, 1, 31),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 31),
      });
    });
  });

  group('recurring rules', () {
    test('materializeDueRules inserts one transaction per missed occurrence '
        'and advances nextRunOn; a second call inserts nothing more', () async {
      final rule = await repository.addRule(
        amount: 4500,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: DateTime(2026, 1, 15),
      );

      final today = DateTime(2026, 3, 15);
      final inserted = await repository.materializeDueRules(today);
      expect(inserted, 3);

      final transactions = await repository
          .watchTransactions(
            from: DateTime(2026, 1, 1),
            to: DateTime(2026, 3, 31),
          )
          .first;
      expect(transactions, hasLength(3));
      expect(transactions.every((t) => t.recurringRuleId == rule.id), isTrue);
      expect(transactions.map((t) => t.occurredOn).toSet(), {
        DateTime(2026, 1, 15),
        DateTime(2026, 2, 15),
        DateTime(2026, 3, 15),
      });

      final rules = await repository.watchRules().first;
      expect(rules.single.nextRunOn, DateTime(2026, 4, 15));

      final again = await repository.materializeDueRules(today);
      expect(again, 0);
      expect(
        await repository
            .watchTransactions(
              from: DateTime(2026, 1, 1),
              to: DateTime(2026, 3, 31),
            )
            .first,
        hasLength(3),
      );
    });

    test(
      'setRuleActive(false) excludes the rule from materialization',
      () async {
        final rule = await repository.addRule(
          amount: 1000,
          type: TransactionType.expense,
          paidBy: Payer.shared,
          frequency: Frequency.weekly,
          nextRunOn: DateTime.utc(2026, 1, 1),
        );
        await repository.setRuleActive(rule.id, false);

        final inserted = await repository.materializeDueRules(
          DateTime.utc(2026, 3, 1),
        );

        expect(inserted, 0);
        final rules = await repository.watchRules().first;
        expect(rules.single.isActive, isFalse);
      },
    );

    test('updateRule overwrites fields; deleteRule hides it', () async {
      final rule = await repository.addRule(
        amount: 1000,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.weekly,
        nextRunOn: DateTime.utc(2026, 1, 1),
      );

      await repository.updateRule(rule.id, amount: 1200, note: 'Rent');
      var rules = await repository.watchRules().first;
      expect(rules.single.amount, 1200);
      expect(rules.single.note, 'Rent');

      await repository.deleteRule(rule.id);
      rules = await repository.watchRules().first;
      expect(rules, isEmpty);
    });

    test('materializeDueRules derives the same transaction id on two '
        'independent devices for the same rule and occurrence, so a second '
        "device's materialization converges instead of duplicating", () async {
      // Simulates both partners' devices independently materializing
      // the same recurring rule: two separate in-memory databases, each
      // with its own repository, holding the same rule row (as sync
      // would replicate it) with the same id.
      final rule = await repository.addRule(
        amount: 4500,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: DateTime.utc(2026, 1, 15),
      );

      final otherDb = AppDatabase.forTesting();
      addTearDown(otherDb.close);
      final otherCurrent = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'u2',
          partnerId: 'u1',
          currency: 'EUR',
          user1Id: 'u1',
        );
      final otherRepository = DriftFinanceRepository(
        otherDb,
        otherCurrent,
        FixedClock(now),
      );
      await otherDb.recurringRulesDao.upsertRule(
        RecurringRulesCompanion.insert(
          id: rule.id,
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          amount: rule.amount,
          type: rule.type,
          paidBy: rule.paidBy,
          frequency: rule.frequency,
          nextRunOn: rule.nextRunOn,
        ),
      );

      final today = DateTime.utc(2026, 3, 15);
      final insertedHere = await repository.materializeDueRules(today);
      final insertedThere = await otherRepository.materializeDueRules(today);
      expect(insertedHere, 3);
      expect(insertedThere, 3);

      final idsHere =
          (await repository
                  .watchTransactions(
                    from: DateTime.utc(2026, 1, 1),
                    to: DateTime.utc(2026, 3, 31),
                  )
                  .first)
              .map((t) => t.id)
              .toSet();
      final idsThere =
          (await otherRepository
                  .watchTransactions(
                    from: DateTime.utc(2026, 1, 1),
                    to: DateTime.utc(2026, 3, 31),
                  )
                  .first)
              .map((t) => t.id)
              .toSet();

      expect(idsHere, hasLength(3));
      // Both devices land on the exact same three ids, so a remote
      // upsert of one device's rows into the other converges onto the
      // same rows instead of creating duplicates.
      expect(idsHere, idsThere);

      // Re-running materialization for the same rule (e.g. the
      // materializer firing again on the same device) must still
      // insert nothing new: the local unique index dedupes it.
      expect(await repository.materializeDueRules(today), 0);
    });
  });
}
