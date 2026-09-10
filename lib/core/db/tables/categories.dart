import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A transaction category (e.g. Groceries, Rent).
@DataClassName('CategoryRow')
class Categories extends Table with SyncedColumns {
  TextColumn get name => text()();
  TextColumn get icon => text()();

  /// Hex color, e.g. `#FF8A65`.
  TextColumn get color => text()();
  TextColumn get kind => text().map(categoryKindConverter)();
}
