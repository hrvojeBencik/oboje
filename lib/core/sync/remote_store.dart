/// A single row change, as read from or pushed to a [RemoteStore]: the
/// table it belongs to, its id, its full JSON representation (snake_case
/// keys, matching the Postgres schema — see `core/db/remote_json.dart`),
/// and the row's `updated_at` used for last-write-wins conflict
/// resolution.
class RemoteChange {
  const RemoteChange({
    required this.tableName,
    required this.rowId,
    required this.row,
    required this.updatedAt,
  });

  final String tableName;
  final String rowId;
  final Map<String, Object?> row;
  final DateTime updatedAt;
}

/// Abstraction over the backend [SyncEngine] pushes local writes to and
/// pulls remote writes from. M0 ships only [FakeRemoteStore]; a Supabase
/// implementation replaces it in M1.
abstract class RemoteStore {
  /// Upsert a full row. Throws [RemoteRejected] for non-retryable errors,
  /// any other exception is retryable.
  Future<void> upsert(String tableName, Map<String, Object?> row);

  /// Partial update by id: writes only the columns in [patch] (which also
  /// carries `id`) to the existing row, leaving every other column as the
  /// server has it. Returns the full updated row as the server now has it, or
  /// `null` when no such row exists remotely (or it is not visible to this
  /// user).
  /// Throws [RemoteRejected] for non-retryable errors, any other exception
  /// is retryable.
  Future<Map<String, Object?>?> update(
    String tableName,
    Map<String, Object?> patch,
  );

  /// Soft delete: sets deleted_at remotely.
  Future<void> delete(String tableName, String rowId, DateTime deletedAt);

  /// All rows of [tableName] for [partnershipId] changed after [since]
  /// (null = everything).
  Future<List<RemoteChange>> pullSince(
    String tableName,
    String partnershipId,
    DateTime? since,
  );

  /// Live changes for the partnership across all tables.
  Stream<RemoteChange> changes(String partnershipId);

  /// Reconnects the realtime subscription behind the most recent [changes]
  /// call if it isn't currently connected; a no-op otherwise (including
  /// when nothing has subscribed to [changes] yet). Called by
  /// `LifecycleSync` after the app resumes from the background, since a
  /// dropped channel's own reconnect backoff may not have caught up yet —
  /// see `RealtimeChannelManager`. [FakeRemoteStore] models no realtime
  /// connection of its own, so it implements this as a no-op.
  Future<void> ensureConnected();
}

/// Thrown by [RemoteStore.upsert] / [RemoteStore.delete] for errors that
/// should never be retried (e.g. validation, permission). [SyncEngine]
/// drops the outbox row instead of scheduling a retry when it sees this.
class RemoteRejected implements Exception {
  RemoteRejected(this.reason);

  final String reason;

  @override
  String toString() => 'RemoteRejected: $reason';
}
