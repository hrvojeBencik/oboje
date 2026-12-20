import 'dart:async';

import 'package:injectable/injectable.dart';

import 'remote_store.dart';

/// In-memory [RemoteStore]: keeps every synced table's rows in a nested
/// map. Registered as the `RemoteStore` for [Environment.test] only, where
/// it also doubles as a test double via [failNextWith], [rejectNext],
/// [calls] and [pushChange]. `prod` uses `SupabaseRemoteStore` instead
/// (see `core/sync/supabase_remote_store.dart`).
@LazySingleton(as: RemoteStore, env: [Environment.test])
class FakeRemoteStore implements RemoteStore {
  final Map<String, Map<String, Map<String, Object?>>> _tables = {};
  final StreamController<RemoteChange> _changesController =
      StreamController<RemoteChange>.broadcast();

  /// One entry per [upsert] / [update] / [delete] call, in call order, e.g.
  /// `'upsert:lists:l1'` / `'delete:lists:l1'`. Never cleared automatically.
  final List<String> calls = [];

  Object? _nextError;
  String? _nextRejectReason;
  int _pendingSuccessesBeforeError = 0;

  /// The [afterSuccesses]-th [upsert]/[delete] call after this is set (1
  /// meaning the very next one, the default) throws [error] instead of
  /// writing; the calls before it succeed normally. Consumed once.
  void failNextWith(Object error, {int afterSuccesses = 0}) {
    _nextError = error;
    _pendingSuccessesBeforeError = afterSuccesses;
  }

  /// While set, every [pullSince] throws [error] (e.g. no network);
  /// `null` makes pulls succeed again.
  Object? pullError;

  /// The next [upsert] or [delete] call throws `RemoteRejected(reason)`
  /// instead of writing. Consumed once.
  void rejectNext(String reason) => _nextRejectReason = reason;

  /// Injects [change] as if it arrived from another device: stores it and
  /// emits it on [changes].
  void pushChange(RemoteChange change) {
    (_tables[change.tableName] ??= {})[change.rowId] = change.row;
    _changesController.add(change);
  }

  void _maybeThrow(String tableName, String rowId, String op) {
    calls.add('$op:$tableName:$rowId');
    final rejectReason = _nextRejectReason;
    if (rejectReason != null) {
      _nextRejectReason = null;
      throw RemoteRejected(rejectReason);
    }
    final error = _nextError;
    if (error != null) {
      if (_pendingSuccessesBeforeError > 0) {
        _pendingSuccessesBeforeError--;
        return;
      }
      _nextError = null;
      throw error;
    }
  }

  @override
  Future<void> upsert(String tableName, Map<String, Object?> row) async {
    final rowId = row['id']! as String;
    _maybeThrow(tableName, rowId, 'upsert');
    (_tables[tableName] ??= {})[rowId] = row;
  }

  @override
  Future<Map<String, Object?>?> update(
    String tableName,
    Map<String, Object?> patch,
  ) async {
    final rowId = patch['id']! as String;
    _maybeThrow(tableName, rowId, 'update');
    final existing = _tables[tableName]?[rowId];
    if (existing == null) return null;
    return _tables[tableName]![rowId] = {...existing, ...patch};
  }

  @override
  Future<void> delete(
    String tableName,
    String rowId,
    DateTime deletedAt,
  ) async {
    _maybeThrow(tableName, rowId, 'delete');
    final table = _tables[tableName] ??= {};
    final existing = table[rowId];
    table[rowId] = {
      ...?existing,
      'id': rowId,
      'deleted_at': deletedAt.toUtc().toIso8601String(),
    };
  }

  @override
  Future<List<RemoteChange>> pullSince(
    String tableName,
    String partnershipId,
    DateTime? since,
  ) async {
    calls.add('pullSince:$tableName');
    final pullFailure = pullError;
    if (pullFailure != null) throw pullFailure;
    final table = _tables[tableName] ?? const {};
    final result = <RemoteChange>[];
    for (final row in table.values) {
      if (!_belongsToPartnership(tableName, row, partnershipId)) continue;
      final updatedAt = DateTime.parse(row['updated_at']! as String);
      if (since != null && !updatedAt.isAfter(since)) continue;
      result.add(
        RemoteChange(
          tableName: tableName,
          rowId: row['id']! as String,
          row: row,
          updatedAt: updatedAt,
        ),
      );
    }
    return result;
  }

  bool _belongsToPartnership(
    String tableName,
    Map<String, Object?> row,
    String partnershipId,
  ) {
    if (tableName == 'partnerships') return row['id'] == partnershipId;
    return row['partnership_id'] == partnershipId;
  }

  @override
  Stream<RemoteChange> changes(String partnershipId) =>
      _changesController.stream;

  /// No realtime connection to reconnect in this in-memory double; still
  /// logged to [calls] so tests (e.g. `LifecycleSync`'s) can assert it was
  /// invoked.
  @override
  Future<void> ensureConnected() async {
    calls.add('ensureConnected');
  }
}
