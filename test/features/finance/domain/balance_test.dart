import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/features/finance/domain/balance.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';

Transaction tx(
  int amount, {
  Payer paidBy = Payer.user1,
  int bps = 5000,
  TransactionType type = TransactionType.expense,
  DateTime? on,
}) => Transaction(
  id: 'id-$amount-$bps-${on?.millisecondsSinceEpoch}',
  amount: amount,
  type: type,
  paidBy: paidBy,
  user1ShareBps: bps,
  occurredOn: on ?? DateTime(2026, 11, 3),
  createdBy: 'u1',
  updatedAt: DateTime(2026, 11, 3),
);

Transaction settlement(int amount, Payer paidBy, DateTime on) =>
    tx(amount, type: TransactionType.settlement, paidBy: paidBy, on: on);

void main() {
  group('splitShares', () {
    test('shares always sum to the amount, remainder to the payer', () {
      for (final int amount in [1, 99, 101, 4283, 10000]) {
        for (final int bps in [0, 500, 3333, 5000, 6000, 9999, 10000]) {
          for (final Payer payer in Payer.values) {
            final SplitShares s = splitShares(
              amount: amount,
              user1ShareBps: bps,
              payer: payer,
            );
            expect(s.user1 + s.user2, amount);
            expect(s.user1, greaterThanOrEqualTo(0));
            expect(s.user2, greaterThanOrEqualTo(0));
          }
        }
      }
    });

    test('odd cent goes to the payer', () {
      expect(
        splitShares(amount: 101, user1ShareBps: 5000, payer: Payer.user1),
        (user1: 51, user2: 50),
      );
      expect(
        splitShares(amount: 101, user1ShareBps: 5000, payer: Payer.user2),
        (user1: 50, user2: 51),
      );
    });
  });

  group('owedToUser1', () {
    test('50/50 expense: the other partner owes half', () {
      expect(owedToUser1(tx(10000)), 5000);
      expect(owedToUser1(tx(10000, paidBy: Payer.user2)), -5000);
    });

    test('odd cents: the non-payer owes the rounded-down half', () {
      expect(owedToUser1(tx(101)), 50);
      expect(owedToUser1(tx(101, paidBy: Payer.user2)), -50);
    });

    test('custom 60/40, user1 paid: user2 owes 40%', () {
      expect(owedToUser1(tx(12000, bps: 6000)), 4800);
    });

    test('custom 60/40, user2 paid: user1 owes 60%', () {
      expect(owedToUser1(tx(12000, bps: 6000, paidBy: Payer.user2)), -7200);
    });

    test('custom with odd cents', () {
      // 42,83 at 60/40 paid by user1: user2 share floor(1713.2) = 1713.
      expect(owedToUser1(tx(4283, bps: 6000)), 1713);
      // Paid by user2: user1 share floor(2569.8) = 2569.
      expect(owedToUser1(tx(4283, bps: 6000, paidBy: Payer.user2)), -2569);
    });

    test('just me: the payer bears everything, no debt', () {
      expect(owedToUser1(tx(5000, bps: 10000)), 0);
      expect(owedToUser1(tx(5000, bps: 0, paidBy: Payer.user2)), 0);
    });

    test('for partner: the other partner bears everything', () {
      expect(owedToUser1(tx(5000, bps: 0)), 5000);
      expect(owedToUser1(tx(5000, bps: 10000, paidBy: Payer.user2)), -5000);
    });

    test('joint payer never changes the balance', () {
      expect(owedToUser1(tx(5000, paidBy: Payer.shared)), 0);
      expect(owedToUser1(tx(5000, paidBy: Payer.shared, bps: 0)), 0);
    });

    test('income and fund rows never change the balance', () {
      for (final TransactionType type in [
        TransactionType.income,
        TransactionType.fundDeposit,
        TransactionType.fundWithdrawal,
      ]) {
        expect(owedToUser1(tx(5000, type: type)), 0);
      }
    });

    test('settlement moves its full amount, ignoring the split', () {
      final DateTime on = DateTime(2026, 11, 3);
      expect(owedToUser1(settlement(3000, Payer.user1, on)), 3000);
      expect(owedToUser1(settlement(3000, Payer.user2, on)), -3000);
      expect(owedToUser1(settlement(3000, Payer.shared, on)), 0);
      expect(
        owedToUser1(tx(3000, type: TransactionType.settlement, bps: 0)),
        3000,
      );
    });
  });

  group('computeRunningBalance', () {
    test('empty list is zero with no start date', () {
      final RunningBalance b = computeRunningBalance([], isUser1: true);
      expect(b.amount, 0);
      expect(b.since, isNull);
    });

    test('carries over several months and is signed per viewer', () {
      final List<Transaction> txns = [
        tx(10000, on: DateTime(2026, 9, 10)),
        tx(4000, paidBy: Payer.user2, on: DateTime(2026, 10, 5)),
        tx(6000, on: DateTime(2026, 11, 1)),
      ];
      final RunningBalance me = computeRunningBalance(txns, isUser1: true);
      expect(me.amount, 5000 - 2000 + 3000);
      expect(me.since, DateTime(2026, 9, 10));
      expect(me.months.map((MonthBalance m) => m.amount), [5000, -2000, 3000]);
      expect(me.carriedOver, 0);
      final RunningBalance partner = computeRunningBalance(
        txns,
        isUser1: false,
      );
      expect(partner.amount, -me.amount);
    });

    test('a settlement for the full balance brings it to zero', () {
      final List<Transaction> txns = [
        tx(10000, on: DateTime(2026, 9, 10)),
        tx(6000, on: DateTime(2026, 10, 1), bps: 6000),
      ];
      final int owed = computeRunningBalance(txns, isUser1: true).amount;
      expect(owed, 5000 + 2400);
      final RunningBalance after = computeRunningBalance([
        ...txns,
        settlement(owed, Payer.user2, DateTime(2026, 11, 16)),
      ], isUser1: true);
      expect(after.amount, 0);
      expect(after.since, DateTime(2026, 11, 16));
      expect(after.months, isEmpty);
    });

    test('after a settlement only newer rows build the balance', () {
      final RunningBalance b = computeRunningBalance([
        tx(10000, on: DateTime(2026, 9, 10)),
        settlement(5000, Payer.user2, DateTime(2026, 10, 1)),
        tx(2000, on: DateTime(2026, 11, 2)),
      ], isUser1: true);
      expect(b.amount, 1000);
      expect(b.since, DateTime(2026, 10, 1));
      expect(b.months, [(month: DateTime(2026, 11), amount: 1000)]);
      expect(b.carriedOver, 0);
    });

    test('editing an old expense changes the balance', () {
      final Transaction old = tx(10000, on: DateTime(2026, 9, 10));
      final Transaction edited = old.copyWith(amount: 20000);
      expect(computeRunningBalance([old], isUser1: true).amount, 5000);
      expect(computeRunningBalance([edited], isUser1: true).amount, 10000);
    });

    test('a backdated row before the last settlement is carried over', () {
      final RunningBalance b = computeRunningBalance([
        tx(10000, on: DateTime(2026, 9, 10)),
        settlement(5000, Payer.user2, DateTime(2026, 10, 1)),
        tx(2000, on: DateTime(2026, 9, 20)),
      ], isUser1: true);
      expect(b.amount, 1000);
      expect(b.months, isEmpty);
      expect(b.carriedOver, 1000);
    });

    test('mixed splits sum exactly', () {
      final RunningBalance b = computeRunningBalance([
        tx(10000),
        tx(4283, bps: 6000, paidBy: Payer.user2),
        tx(999, bps: 0),
        tx(999, bps: 10000),
        tx(777, paidBy: Payer.shared),
      ], isUser1: true);
      expect(b.amount, 5000 - 2569 + 999);
    });
  });

  group('former partner (unknown created_by)', () {
    Transaction byFormer(int amount, Payer paidBy) =>
        tx(amount, paidBy: paidBy).copyWith(createdBy: 'deleted-user');

    test('the balance follows paidBy, never createdBy, and does not throw', () {
      // user1 is the signed-in user; the former partner was user2.
      final List<Transaction> rows = [
        byFormer(1000, Payer.user2), // former partner paid: I owe 500
        byFormer(600, Payer.user1), // paid by me, entered by former: +300
      ];
      expect(owedToUser1(rows[0]), -500);
      expect(owedToUser1(rows[1]), 300);
      expect(computeRunningBalance(rows, isUser1: true).amount, -200);
      expect(computeRunningBalance(rows, isUser1: false).amount, 200);
    });

    test(
      'shared and income rows entered by a former partner change nothing',
      () {
        final List<Transaction> rows = [
          byFormer(1000, Payer.shared),
          byFormer(800, Payer.user2).copyWith(type: TransactionType.income),
        ];
        expect(computeRunningBalance(rows, isUser1: true).amount, 0);
      },
    );
  });
}
