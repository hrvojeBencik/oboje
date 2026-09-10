import 'package:drift/drift.dart';

import '../converters.dart';

/// A queued local write waiting to be pushed to the remote store.
@DataClassName('OutboxRow')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();

  /// Stored as SQL column `table_name`; the Dart getter is renamed to
  /// avoid colliding with [Table.tableName], which overrides the SQL
  /// name of this table itself.
  TextColumn get targetTable => text().named('table_name')();
  TextColumn get rowId => text()();
  TextColumn get op => text().map(outboxOpConverter)();

  /// The row serialized as JSON with snake_case keys.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
}
