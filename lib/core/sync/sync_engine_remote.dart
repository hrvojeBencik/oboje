part of 'sync_engine.dart';

/// [SyncEngine.pullAll] and [SyncEngine.applyRemote]: the "pull remote
/// changes into Drift" half of the engine, split out of `sync_engine.dart`
/// to keep that file under the ~200-line guideline. A `part of` file
/// shares its library's imports and privacy scope, so this can still
/// reach [SyncEngine]'s private `_db` / `_remote` fields directly.
extension SyncEngineRemote on SyncEngine {
  /// For each synced table, pulls everything after its last recorded pull
  /// timestamp, applies it, then advances that timestamp to the newest
  /// `updatedAt` seen (left unchanged when nothing came back).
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
  }

  /// Applies one incoming remote change with last-write-wins semantics via
  /// the matching DAO; never enqueues. Unknown tables are logged and
  /// ignored.
  Future<void> applyRemote(RemoteChange change) async {
    switch (change.tableName) {
      case 'partnerships':
        await _db.partnershipDao.applyRemote(
          RemoteJson.toPartnershipRow(change.row),
        );
      case 'lists':
        await _db.listsDao.applyRemoteList(RemoteJson.toListRow(change.row));
      case 'list_items':
        await _db.listsDao.applyRemoteItem(
          RemoteJson.toListItemRow(change.row),
        );
      case 'attachments':
        await _db.attachmentsDao.applyRemote(
          RemoteJson.toAttachmentRow(change.row),
        );
      case 'categories':
        await _db.financeDao.applyRemoteCategory(
          RemoteJson.toCategoryRow(change.row),
        );
      case 'funds':
        await _db.financeDao.applyRemoteFund(RemoteJson.toFundRow(change.row));
      case 'transactions':
        await _db.financeDao.applyRemoteTransaction(
          RemoteJson.toTransactionRow(change.row),
        );
      case 'recurring_rules':
        await _db.recurringRulesDao.applyRemoteRule(
          RemoteJson.toRecurringRuleRow(change.row),
        );
      case 'events':
        await _db.eventsDao.applyRemoteEvent(RemoteJson.toEventRow(change.row));
      default:
        debugPrint(
          'SyncEngine: no applyRemote handler for table '
          '"${change.tableName}"',
        );
    }
  }
}
