import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A shared list (simple checklist or complex planning list).
@DataClassName('ListRow')
class Lists extends Table with SyncedColumns {
  TextColumn get name => text()();
  TextColumn get icon => text().nullable()();
  TextColumn get type => text().map(listTypeConverter)();
  IntColumn get position => integer()();

  /// Optional budget in minor units of the partnership currency.
  IntColumn get budgetMinor => integer().nullable()();
}
