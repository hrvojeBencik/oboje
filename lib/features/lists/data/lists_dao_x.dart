import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/lists_dao.dart';

/// Small read/write-preparation helpers for `ListsDao`, used only by
/// [DriftListsRepository](repositories/drift_lists_repository.dart) and
/// kept out of that file to stay within its line budget.
extension ListsDaoX on ListsDao {
  /// The list with [id], or throws a [StateError] if it doesn't exist or
  /// is soft-deleted.
  Future<ListRow> requireList(String id) async {
    final row = await watchList(id).first;
    if (row == null) throw StateError('list not found: $id');
    return row;
  }

  /// The item with [id], or throws a [StateError] if it doesn't exist or
  /// is soft-deleted.
  Future<ListItemRow> requireItem(String id) async {
    final row = await getItem(id);
    if (row == null) throw StateError('item not found: $id');
    return row;
  }

  /// One past the highest current list position within [partnershipId],
  /// or `0` when there are no lists yet.
  Future<int> nextListPosition(String partnershipId) async {
    final rows = await watchLists(partnershipId).first;
    return rows.isEmpty ? 0 : rows.map((r) => r.position).reduce(math.max) + 1;
  }

  /// One past the highest current item position within [listId], or `0`
  /// when the list has no items yet.
  Future<int> nextItemPosition(String listId) async {
    final rows = await watchItems(listId).first;
    return rows.isEmpty ? 0 : rows.map((r) => r.position).reduce(math.max) + 1;
  }
}

/// `Value.absent()` (keep the column unchanged) for `null`, `Value(value)`
/// otherwise. Used to build partial update companions from optional
/// method parameters.
Value<T?> optionalValue<T extends Object>(T? value) =>
    value == null ? const Value.absent() : Value(value);
