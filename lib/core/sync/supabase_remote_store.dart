import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'realtime_channel_manager.dart';
import 'remote_store.dart';
import 'sync_engine.dart';

/// Postgres error codes [SyncEngine] should never retry: the write is
/// permanently invalid, not a transient network/server problem, so
/// retrying it forever would only block every other outbox row behind it
/// (see `SyncEngine.drain`).
///
/// Any code in class `42` (syntax/access — e.g. `42501` RLS denied,
/// `42703` undefined column), `23` (integrity constraint — e.g. `23503`
/// foreign key, `23505` unique) or `22` (data exception — e.g. `22P02`
/// invalid input syntax) is a permanent, client-side mistake in the row
/// being sent: no amount of retrying fixes it. Everything else —
/// PostgREST's own `PGRST*` codes, Postgres connection-class `08*`,
/// operator-intervention class `57*`, and `null` (a bare network error,
/// which carries no Postgres code at all) — is transient and stays
/// retryable.
bool isRejectedCode(String? code) {
  if (code == null) return false;
  return code.startsWith('42') ||
      code.startsWith('23') ||
      code.startsWith('22');
}

/// Builds a [RemoteChange] from a raw row returned by PostgREST or a
/// realtime payload: `updated_at` (an ISO-8601 timestamp, or a bare
/// `'2026-09-11'` date string for date-only columns — both parse fine
/// with [DateTime.parse]) is normalized to UTC, the row is kept as-is,
/// and [RemoteChange.rowId] comes from `row['id']`.
RemoteChange remoteChangeFromRow(String table, Map<String, Object?> row) =>
    RemoteChange(
      tableName: table,
      rowId: row['id']! as String,
      row: row,
      updatedAt: DateTime.parse(row['updated_at']! as String).toUtc(),
    );

/// The column [changes] and [pullSince] filter each synced table on:
/// `partnerships` rows are identified by their own `id`, every other
/// synced table carries a `partnership_id` foreign key.
String _filterColumn(String table) =>
    table == 'partnerships' ? 'id' : 'partnership_id';

/// [RemoteStore] backed directly by Supabase: Postgres via PostgREST for
/// [upsert] / [delete] / [pullSince], Realtime's Postgres Changes for
/// [changes]. See `core/sync/sync_engine.dart` for how the results are
/// consumed and `core/sync/fake_remote_store.dart` for the in-memory
/// double used in tests.
@LazySingleton(as: RemoteStore, env: [Environment.prod])
class SupabaseRemoteStore implements RemoteStore {
  SupabaseRemoteStore(this._client);

  final SupabaseClient _client;

  /// Backs the most recent live [changes] subscription, if one is
  /// currently listened to. [ensureConnected] asks it to reconnect right
  /// away when the app resumes — see `LifecycleSync`.
  RealtimeChannelManager<RealtimeChannel>? _activeManager;

  @override
  Future<void> upsert(String tableName, Map<String, Object?> row) async {
    try {
      // `updated_at` is stamped server-side by a trigger; sending
      // whatever value the outbox has is harmless, the trigger overrides
      // it on write.
      await _client.from(tableName).upsert(row, onConflict: 'id');
    } on PostgrestException catch (e) {
      if (isRejectedCode(e.code)) throw RemoteRejected(e.message);
      rethrow;
    }
  }

  @override
  Future<Map<String, Object?>?> update(
    String tableName,
    Map<String, Object?> patch,
  ) async {
    try {
      final id = patch['id']! as String;
      final body = {...patch}..remove('id');
      // `select` makes PostgREST return the updated rows, so an empty
      // result means the row doesn't exist (or isn't visible).
      final rows = await _client
          .from(tableName)
          .update(body)
          .eq('id', id)
          .select();
      return rows.isEmpty ? null : rows.first;
    } on PostgrestException catch (e) {
      if (isRejectedCode(e.code)) throw RemoteRejected(e.message);
      rethrow;
    }
  }

  @override
  Future<void> delete(
    String tableName,
    String rowId,
    DateTime deletedAt,
  ) async {
    try {
      await _client
          .from(tableName)
          .update(<String, Object?>{
            'deleted_at': deletedAt.toUtc().toIso8601String(),
          })
          .eq('id', rowId);
    } on PostgrestException catch (e) {
      if (isRejectedCode(e.code)) throw RemoteRejected(e.message);
      rethrow;
    }
  }

  @override
  Future<List<RemoteChange>> pullSince(
    String tableName,
    String partnershipId,
    DateTime? since,
  ) async {
    try {
      var query = _client
          .from(tableName)
          .select()
          .eq(_filterColumn(tableName), partnershipId);
      if (since != null) {
        query = query.gt('updated_at', since.toUtc().toIso8601String());
      }
      final rows = await query.order('updated_at').limit(1000);
      return [
        for (final row in rows)
          remoteChangeFromRow(tableName, row as Map<String, Object?>),
      ];
    } on PostgrestException catch (e) {
      if (isRejectedCode(e.code)) throw RemoteRejected(e.message);
      rethrow;
    }
  }

  @override
  Stream<RemoteChange> changes(String partnershipId) {
    late final StreamController<RemoteChange> controller;

    RealtimeChannel createChannel() {
      final ch = _client.channel('sync:$partnershipId');
      for (final table in SyncEngine.syncedTables) {
        ch.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: table,
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: _filterColumn(table),
            value: partnershipId,
          ),
          callback: (payload) {
            // Deletes are soft (an UPDATE that sets deleted_at); a real
            // Postgres DELETE event carries no `new` row, so there is
            // nothing meaningful to apply — ignore it.
            if (payload.newRecord.isEmpty) return;
            controller.add(remoteChangeFromRow(table, payload.newRecord));
          },
        );
      }
      return ch;
    }

    controller = StreamController<RemoteChange>.broadcast(
      onListen: () {
        final manager = RealtimeChannelManager<RealtimeChannel>(
          createChannel: createChannel,
          subscribe: (channel, callback) => channel.subscribe(callback),
          removeChannel: (channel) async {
            await _client.removeChannel(channel);
          },
        );
        _activeManager = manager;
        manager.start();
      },
      onCancel: () async {
        final manager = _activeManager;
        _activeManager = null;
        await manager?.stop();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> ensureConnected() async {
    await _activeManager?.ensureConnected();
  }
}
