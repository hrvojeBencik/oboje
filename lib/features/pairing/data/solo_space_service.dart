import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/tables/synced_table.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/sync/sync_engine.dart';
import '../domain/repositories/partnership_repository.dart';

/// What joining someone else's space needs to know about, and do with, the
/// caller's own solo space.
@lazySingleton
class SoloSpaceService {
  SoloSpaceService(this._db, this._syncEngine, this._current);

  final AppDatabase _db;
  final SyncEngine _syncEngine;
  final CurrentPartnership _current;

  /// How long [flush] waits between attempts. `static` so tests can
  /// shorten it.
  @visibleForTesting
  static Duration flushRetryDelay = const Duration(milliseconds: 500);

  static const int _flushAttempts = 3;

  /// Whether the current space is solo and holds anything worth bringing
  /// along: a list, a transaction, a recurring rule, a savings goal or an
  /// event that is not deleted. The default categories do not count.
  Future<bool> hasData() async {
    final String? id = _current.partnershipId;
    if (id == null || !_current.isSolo) return false;
    return await _hasRows(_db.lists, id) ||
        await _hasRows(_db.transactions, id) ||
        await _hasRows(_db.recurringRules, id) ||
        await _hasRows(_db.funds, id) ||
        await _hasRows(_db.events, id);
  }

  Future<bool> _hasRows<T extends SyncedColumns, D>(
    TableInfo<T, D> table,
    String partnershipId,
  ) async {
    final List<D> rows =
        await (_db.select(table)
              ..where(
                (T t) =>
                    t.partnershipId.equals(partnershipId) &
                    t.deletedAt.isNull(),
              )
              ..limit(1))
            .get();
    return rows.isNotEmpty;
  }

  /// Sends everything the device still holds back (the outbox, and photos
  /// that have not been uploaded) so that the server has all of it before
  /// the rows are moved there. Throws [PairingFailure] `sync_incomplete`
  /// when that cannot be done, e.g. because the device is offline.
  Future<void> flush() async {
    for (int attempt = 0; attempt < _flushAttempts; attempt++) {
      await _syncEngine.drain();
      final bool clean =
          await _db.outboxDao.pendingCount() == 0 &&
          (await _db.attachmentsDao.pendingUploads()).isEmpty;
      if (clean) return;
      if (attempt < _flushAttempts - 1) {
        await Future<void>.delayed(flushRetryDelay);
      }
    }
    throw const PairingFailure('sync_incomplete');
  }
}
