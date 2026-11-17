import 'package:drift/drift.dart';

import 'synced_table.dart';

/// An item within a [Lists] row. Simple lists only populate [itemText],
/// [isChecked] and [position]; the remaining columns are complex-list only.
@DataClassName('ListItemRow')
class ListItems extends Table with SyncedColumns {
  TextColumn get listId => text()();

  /// Stored as SQL column `text`; the Dart getter is renamed to avoid
  /// colliding with [Table.text], the column-builder method.
  TextColumn get itemText => text().named('text')();

  BoolColumn get isChecked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get checkedAt => dateTime().nullable()();

  /// Who ticked the item; null when unchecked or ticked before this existed.
  TextColumn get checkedBy => text().nullable()();
  IntColumn get position => integer()();
  TextColumn get description => text().nullable()();
  TextColumn get url => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  IntColumn get estimatedCost => integer().nullable()();
  TextColumn get assignedTo => text().nullable()();
  BoolColumn get isPurchased => boolean().withDefault(const Constant(false))();
  TextColumn get linkedTransactionId => text().nullable()();
}
