import 'package:drift/drift.dart';

/// Tracks the last successful pull timestamp per synced table.
@DataClassName('SyncStateRow')
class SyncState extends Table {
  /// Stored as SQL column `table_name`; the Dart getter is renamed to
  /// avoid colliding with [Table.tableName], which overrides the SQL
  /// name of this table itself.
  TextColumn get targetTable => text().named('table_name')();
  DateTimeColumn get lastPulledAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {targetTable};
}
