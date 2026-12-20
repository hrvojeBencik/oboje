part of 'sync_engine.dart';

/// [SyncEngine.pullAll] and [SyncEngine.applyRemote]: the "pull remote
/// changes into Drift" half of the engine, split out of `sync_engine.dart`
/// to keep that file under the ~200-line guideline. A `part of` file
/// shares its library's imports and privacy scope, so this can still
/// reach [SyncEngine]'s private `_db` / `_remote` fields directly.
extension SyncEngineRemote on SyncEngine {
  /// For each synced table, pulls everything after its last recorded pull
  /// timestamp, applies it, then advances that timestamp to the newest
  /// `updatedAt` seen (left unchanged when nothing came back). After the
  /// first complete run it records that the initial pull is done (see
  /// `SyncStateDao.watchInitialPullDone`).
  Future<void> pullAll(String partnershipId) async {
    for (final table in SyncEngine.syncedTables) {
      final since = await _db.syncStateDao.lastPulledAt(table);
      final changes = await _remote.pullSince(table, partnershipId, since);

      DateTime? newest;
      for (final change in changes) {
        await applyRemote(change);
        if (newest == null || change.updatedAt.isAfter(newest)) {
          newest = change.updatedAt;
        }
      }
      if (newest != null) {
        await _db.syncStateDao.setLastPulledAt(table, newest);
      }
    }
    await _db.syncStateDao.markInitialPullDone(partnershipId);
  }

  /// [pullAll] for the background callers (start, the poll timer, app
  /// resume): a failed pull is expected whenever the phone is offline or
  /// the server is slow, and the next poll or resume simply tries again,
  /// so it is logged (error type only) instead of escaping as an
  /// unhandled error. Returns whether the pull completed.
  Future<bool> pullAllSafely(String partnershipId) async {
    try {
      await pullAll(partnershipId);
      return true;
    } catch (e) {
      debugPrint('SyncEngine: pull failed: $e');
      AppLogger.warn(
        'sync: pull failed',
        data: {'error': e.runtimeType.toString()},
      );
      return false;
    }
  }

  /// Applies one incoming remote change via the matching DAO; never
  /// enqueues. Unknown tables are logged and ignored.
  ///
  /// Without pending local edits for the row this is last-write-wins on
  /// `updated_at` (done by the DAO). With pending outbox entries for the
  /// row, the remote row is merged first: every column a pending update
  /// patch changed (and a pending soft delete) is laid over the remote
  /// values, and the result is applied even if the remote `updated_at` is
  /// older than the local edit. So the remote's changes to other columns
  /// are taken, and the local edits that haven't reached the server yet are
  /// not wiped from Drift in the meantime. [force] applies the row even when
  /// its `updated_at` isn't newer (used for the server's response to our own
  /// update).
  Future<void> applyRemote(RemoteChange change, {bool force = false}) async {
    final pending = await _db.outboxDao.pendingForRow(
      change.tableName,
      change.rowId,
    );
    var json = change.row;
    var forced = force;
    DateTime? latestLocal;
    for (final entry in pending) {
      if (entry.op == OutboxOp.upsert) continue;
      final payload = jsonDecode(entry.payload) as Map<String, Object?>;
      forced = true;
      if (entry.op == OutboxOp.delete) {
        json = {...json, 'deleted_at': payload['deleted_at']};
      } else {
        final at = DateTime.parse(payload['updated_at']! as String);
        json = {
          ...json,
          for (final e in payload.entries)
            if (e.key != 'id' && e.key != 'updated_at') e.key: e.value,
        };
        if (latestLocal == null || at.isAfter(latestLocal)) latestLocal = at;
      }
    }
    if (latestLocal != null &&
        latestLocal.isAfter(
          DateTime.parse(change.row['updated_at']! as String),
        )) {
      json = {...json, 'updated_at': latestLocal.toUtc().toIso8601String()};
    }
    await _applyRow(change.tableName, json, forced);
  }

  Future<void> _applyRow(
    String table,
    Map<String, Object?> row,
    bool force,
  ) async {
    switch (table) {
      case 'partnerships':
        await _db.partnershipDao.applyRemote(
          RemoteJson.toPartnershipRow(row),
          force: force,
        );
      case 'lists':
        await _db.listsDao.applyRemoteList(
          RemoteJson.toListRow(row),
          force: force,
        );
      case 'list_items':
        await _db.listsDao.applyRemoteItem(
          RemoteJson.toListItemRow(row),
          force: force,
        );
      case 'attachments':
        await _db.attachmentsDao.applyRemote(
          RemoteJson.toAttachmentRow(row),
          force: force,
        );
      case 'categories':
        await _db.financeDao.applyRemoteCategory(
          RemoteJson.toCategoryRow(row),
          force: force,
        );
      case 'funds':
        await _db.financeDao.applyRemoteFund(
          RemoteJson.toFundRow(row),
          force: force,
        );
      case 'transactions':
        await _db.financeDao.applyRemoteTransaction(
          RemoteJson.toTransactionRow(row),
          force: force,
        );
      case 'recurring_rules':
        await _db.recurringRulesDao.applyRemoteRule(
          RemoteJson.toRecurringRuleRow(row),
          force: force,
        );
      case 'events':
        await _db.eventsDao.applyRemoteEvent(
          RemoteJson.toEventRow(row),
          force: force,
        );
      case 'thanks':
        await _db.thanksDao.applyRemoteThanks(
          RemoteJson.toThanksRow(row),
          force: force,
        );
      default:
        debugPrint('SyncEngine: no applyRemote handler for table "$table"');
    }
  }
}
