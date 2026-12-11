import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A single money movement: an expense, income, or a deposit/withdrawal
/// against a fund.
///
/// A partial unique index guarantees that materializing a [RecurringRules]
/// row for a given day is idempotent: at most one transaction may exist per
/// `(recurring_rule_id, occurred_on)` pair, and rows not created from a
/// recurring rule (`recurring_rule_id IS NULL`) are unconstrained.
@TableIndex.sql(
  'CREATE UNIQUE INDEX transactions_recurring_occurred '
  'ON transactions (recurring_rule_id, occurred_on) '
  'WHERE recurring_rule_id IS NOT NULL',
)
@DataClassName('TransactionRow')
class Transactions extends Table with SyncedColumns {
  /// Always positive, minor units.
  IntColumn get amount => integer()();
  TextColumn get type => text().map(transactionTypeConverter)();

  /// Set for `expense` / `income` transactions.
  TextColumn get categoryId => text().nullable()();

  /// Set for `fund_deposit` / `fund_withdrawal` transactions.
  TextColumn get fundId => text().nullable()();
  TextColumn get paidBy => text().map(payerConverter)();
  DateTimeColumn get occurredOn => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get recurringRuleId => text().nullable()();

  /// The list item that created this transaction, if any.
  TextColumn get sourceItemId => text().nullable()();

  /// user1's share of an expense in basis points (5000 = split in half,
  /// 10000 = user1 bears all of it, 0 = user2 does). Existing rows and
  /// remote rows without the field read as 5000.
  IntColumn get user1ShareBps => integer()
      .withDefault(const Constant(5000))
      // ignore: recursive_getters
      .check(user1ShareBps.isBetweenValues(0, 10000))();

  /// Last day (inclusive) of the warranty for what this expense bought, a
  /// date-only value like [occurredOn]; `null` means none. Oboje Plus.
  DateTimeColumn get warrantyUntil => dateTime().nullable()();
}
