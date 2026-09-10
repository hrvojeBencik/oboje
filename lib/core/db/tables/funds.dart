import 'package:drift/drift.dart';

import 'synced_table.dart';

/// A savings goal; balance is derived from transactions, never stored.
@DataClassName('FundRow')
class Funds extends Table with SyncedColumns {
  TextColumn get name => text()();
  TextColumn get icon => text()();

  /// Minor units (e.g. cents).
  IntColumn get targetAmount => integer().nullable()();
  DateTimeColumn get deadline => dateTime().nullable()();
}
