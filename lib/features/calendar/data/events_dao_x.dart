import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/events_dao.dart';

/// Small read-before-write helper for `EventsDao`, used only by
/// [DriftEventsRepository](repositories/drift_events_repository.dart) and
/// kept out of that file to stay within its line budget. Mirrors
/// `FinanceDaoX` (../../finance/data/finance_dao_x.dart).
extension EventsDaoX on EventsDao {
  /// The event with [id], or throws a [StateError] if it doesn't exist or
  /// is soft-deleted.
  Future<EventRow> requireEvent(String id) async {
    final row = await getEvent(id);
    if (row == null) throw StateError('event not found: $id');
    return row;
  }
}

/// `Value.absent()` (keep the column unchanged) for `null`, `Value(value)`
/// otherwise. Copied from `FinanceDaoX.optionalValue`
/// (../../finance/data/finance_dao_x.dart) to keep this feature
/// self-contained.
Value<T?> optionalValue<T extends Object>(T? value) =>
    value == null ? const Value.absent() : Value(value);
