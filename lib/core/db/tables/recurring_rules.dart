import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A template that materializes into a [Transactions] row on a schedule.
@DataClassName('RecurringRuleRow')
class RecurringRules extends Table with SyncedColumns {
  IntColumn get amount => integer()();
  TextColumn get type => text().map(transactionTypeConverter)();
  TextColumn get categoryId => text().nullable()();
  TextColumn get fundId => text().nullable()();
  TextColumn get paidBy => text().map(payerConverter)();
  TextColumn get note => text().nullable()();
  TextColumn get frequency => text().map(frequencyConverter)();
  DateTimeColumn get nextRunOn => dateTime()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  /// Shown in the Subscriptions view (streaming, gym, phone plan) rather
  /// than as an ordinary bill. Only a label: it changes nothing about how
  /// the rule materializes.
  BoolColumn get isSubscription =>
      boolean().withDefault(const Constant(false))();
}
