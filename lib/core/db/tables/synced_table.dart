import 'package:drift/drift.dart';

/// Common columns shared by every partnership-scoped, synced table.
mixin SyncedColumns on Table {
  TextColumn get id => text()();
  TextColumn get partnershipId => text()();
  TextColumn get createdBy => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
