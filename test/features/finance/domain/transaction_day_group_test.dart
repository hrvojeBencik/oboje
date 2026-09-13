import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/transaction_day_group.dart';

Transaction _txn(String id, DateTime occurredOn) => Transaction(
  id: id,
  amount: 1000,
  type: TransactionType.expense,
  categoryId: 'c1',
  paidBy: Payer.shared,
  occurredOn: occurredOn,
  createdBy: 'u1',
  updatedAt: occurredOn,
);

void main() {
  group('groupTransactionsByDay', () {
    test('buckets same-day transactions together, most recent day first', () {
      final t1 = _txn('t1', DateTime(2026, 3, 10, 9));
      final t2 = _txn('t2', DateTime(2026, 3, 10, 18));
      final t3 = _txn('t3', DateTime(2026, 3, 9, 12));

      final groups = groupTransactionsByDay([t1, t2, t3]);

      expect(groups, hasLength(2));
      expect(groups[0].day, DateTime(2026, 3, 10));
      expect(groups[0].transactions, [t1, t2]);
      expect(groups[1].day, DateTime(2026, 3, 9));
      expect(groups[1].transactions, [t3]);
    });

    test('preserves the input order within a day', () {
      final t1 = _txn('t1', DateTime(2026, 3, 10, 18));
      final t2 = _txn('t2', DateTime(2026, 3, 10, 9));

      final groups = groupTransactionsByDay([t1, t2]);

      expect(groups, hasLength(1));
      expect(groups.single.transactions, [t1, t2]);
    });

    test('an empty list produces no groups', () {
      expect(groupTransactionsByDay(const []), isEmpty);
    });
  });
}
