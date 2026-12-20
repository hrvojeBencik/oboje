import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../config/app_logger.dart';
import '../db/app_database.dart';
import '../db/converters.dart';
import '../db/remote_json.dart';
import '../util/clock.dart';
import 'remote_store.dart';
import 'sync_status.dart';

part 'sync_engine_remote.dart';

/// Drains the outbox to [RemoteStore] and applies remote changes back into
/// Drift. UI reads only from Drift; this is the only thing that talks to
/// the network. See `core/db/daos/outbox_dao.dart` for how writes get
/// queued and `core/db/remote_json.dart` for the wire format.
///
/// [pullAll] and [applyRemote] live in `sync_engine_remote.dart` (a `part`
/// of this library) to keep this file under the ~200-line guideline.
@lazySingleton
class SyncEngine {
  SyncEngine(
    this._db,
    this._remote,
    this._clock, {
    @ignoreParam this.pollInterval = const Duration(seconds: 60),
  });

  final AppDatabase _db;
  final RemoteStore _remote;
  final Clock _clock;

  /// How often [start] re-pulls everything for the active partnership as a
  /// safety net, in case the realtime channel or the outbox's own
  /// debounced drain missed something (e.g. a change that arrived while
  /// the channel was reconnecting — see `RealtimeChannelManager`). Cheap:
  /// [pullAll] filters each table by `lastPulledAt`, so a tick with
  /// nothing new does one no-op query per synced table. Overridable so
  /// tests don't wait 60 real seconds.
  final Duration pollInterval;

  /// Tables kept in sync, in the order [pullAll] pulls them.
  static const syncedTables = [
    'partnerships',
    'lists',
    'list_items',
    'attachments',
    'categories',
    'funds',
    'transactions',
    'recurring_rules',
    'events',
    'thanks',
  ];

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  SyncStatus _status = SyncStatus.idle;

  /// The engine's status right now, without subscribing to [status].
  SyncStatus get currentStatus => _status;

  /// idle when the outbox is empty and no rejection is outstanding,
  /// pending while rows wait in the outbox, error after a rejection until
  /// the next drain ends with an empty outbox and no new rejection.
  ///
  /// Replays [currentStatus] to every new subscriber first, so a listener
  /// mounted after the fact (e.g. a `StreamBuilder` built well after the
  /// last transition) still shows the right value instead of stalling on
  /// whatever `initialData` it was given.
  Stream<SyncStatus> get status async* {
    yield currentStatus;
    yield* _statusController.stream;
  }

  bool _draining = false;
  bool _started = false;
  StreamSubscription<RemoteChange>? _changesSub;
  StreamSubscription<int>? _pendingCountSub;
  int _lastPendingCount = 0;
  Timer? _debounceTimer;
  Timer? _retryTimer;
  Timer? _pollTimer;
  String? _activePartnershipId;

  /// Whether [start] has been called and [stop] hasn't since. Used by
  /// `LifecycleSync` to decide whether a resume-triggered resync applies.
  bool get isStarted => _started;

  /// The partnership id passed to [start], or `null` when not started.
  /// Used by `LifecycleSync` to know what to re-pull on resume.
  String? get activePartnershipId => _activePartnershipId;

  /// Set whenever a retry is scheduled after a retryable failure; cleared
  /// when the timer fires or [stop] cancels it. Lets tests assert a retry
  /// was scheduled, with what delay, without waiting for it to fire.
  @visibleForTesting
  Duration? get lastScheduledRetryDelay => _lastScheduledRetryDelay;
  Duration? _lastScheduledRetryDelay;

  @visibleForTesting
  bool get retryScheduled => _retryTimer != null;

  /// Diagnostics only (no UI reads this yet): the reason the most recent
  /// outbox row was dropped — either the remote rejected it
  /// ([RemoteRejected]) or it was dead-lettered locally (stale table, too
  /// many failed attempts). Cleared once a drain finishes with nothing
  /// pending and nothing errored, so a lingering value always reflects an
  /// unresolved problem rather than history.
  String? get lastRejectionMessage => _lastRejectionMessage;
  String? _lastRejectionMessage;

  /// Pulls everything since the last sync, subscribes to live remote
  /// changes and starts draining the outbox. Idempotent: a second call
  /// while already started does nothing.
  Future<void> start(String partnershipId) async {
    if (_started) return;
    _started = true;
    _activePartnershipId = partnershipId;

    // Offline at start is normal: carry on, the poll timer and the next
    // resume pull again.
    await pullAllSafely(partnershipId);

    _changesSub = _remote.changes(partnershipId).listen((change) {
      unawaited(
        applyRemote(change).catchError((Object e) {
          debugPrint('SyncEngine: applying a live change failed: $e');
        }),
      );
    });
    _lastPendingCount = 0;
    _pendingCountSub = _db.outboxDao.watchPendingCount().listen((count) {
      final increased = count > _lastPendingCount;
      _lastPendingCount = count;
      if (increased) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(const Duration(milliseconds: 300), drain);
      }
    });
    _pollTimer = Timer.periodic(pollInterval, (_) {
      unawaited(pullAllSafely(partnershipId));
    });

    await drain();
  }

  /// Cancels live subscriptions and any pending retry/debounce/poll timer.
  /// Does not change [status]: the last known state stays valid.
  ///
  /// Deliberately does not `await` either subscription's `cancel()`:
  /// [_pendingCountSub] wraps a drift "watch" query
  /// (`OutboxDao.watchPendingCount`), and cancelling the last listener on
  /// one of those makes drift's `StreamQueryStore` schedule its own
  /// zero-duration cleanup `Timer` (`markAsClosed`) and only complete the
  /// `cancel()` future once that timer fires. Inside a widget test that
  /// timer is `FakeAsync`-tracked, but nothing advances fake time while
  /// execution is blocked on a plain `await` of that same `cancel()` —
  /// flushing microtasks doesn't fire timers — so awaiting it here
  /// deadlocked `stopBackgroundServices()`
  /// (`core/testing/test_services.dart`) forever in exactly this spot.
  /// Nothing downstream of [stop] needs the subscriptions to have
  /// actually finished tearing down, so dropping the reference and
  /// letting cancellation resolve on its own — the next `pump()` in a
  /// test, or simply the next event-loop turn in production — is enough.
  Future<void> stop() async {
    unawaited(_changesSub?.cancel());
    _changesSub = null;
    unawaited(_pendingCountSub?.cancel());
    _pendingCountSub = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
    _started = false;
    _activePartnershipId = null;
  }

  /// Processes the whole outbox in seq order, 50 rows at a time, fetching
  /// the next batch until none remain (or every remaining row already
  /// failed this round). No single bad row blocks the others: a row whose
  /// push throws a retryable error is marked failed and set aside for the
  /// rest of this call, while every other pending row still gets
  /// processed; if any row failed, one retry timer is scheduled at the
  /// end, backed off from the worst attempt count seen this round.
  ///
  /// A row is dropped outright instead (never retried, [SyncStatus.error]
  /// instead of idle once the round ends) when the remote rejects it
  /// ([RemoteRejected]), its `targetTable` is no longer in [syncedTables]
  /// (cleanup for rows an older app version enqueued for a now-unsynced
  /// table, e.g. stale `profiles` rows), or it has failed more than 20
  /// times.
  ///
  /// Re-entrant calls (a drain already running) return immediately.
  Future<void> drain() async {
    if (_draining) return;
    _draining = true;
    var erroredThisRound = false;
    final failedSeqs = <int>{};
    // Rows whose earlier outbox entry (same table + row id) failed this
    // round: left untouched until the next round so a later edit can never
    // reach the server before the create it depends on.
    final failedRowKeys = <String>{};
    final deferredSeqs = <int>{};
    var worstFailedAttempts = 0;
    try {
      while (true) {
        final rows = await _db.outboxDao.pending(limit: 50);
        final batch = rows.where(
          (row) =>
              !failedSeqs.contains(row.seq) && !deferredSeqs.contains(row.seq),
        );
        if (batch.isEmpty) break;
        _setStatus(SyncStatus.pending);
        for (final row in batch) {
          final rowKey = '${row.targetTable}/${row.rowId}';
          if (failedRowKeys.contains(rowKey)) {
            deferredSeqs.add(row.seq);
          } else if (!syncedTables.contains(row.targetTable)) {
            await _dropRow(row, 'table no longer synced');
            erroredThisRound = true;
          } else if (row.attempts > 20) {
            await _dropRow(row, '${row.attempts} failed attempts');
            erroredThisRound = true;
          } else {
            try {
              final result = await _push(row);
              if (result.applied) {
                await _db.outboxDao.markDone(row.seq);
                await _applyUpdateResponse(row, result.updatedRow);
              } else {
                // An update for a row the server doesn't have (its create
                // was dropped or never happened): nothing to patch, and
                // retrying would jam the queue forever.
                await _dropRow(row, 'row does not exist remotely');
                erroredThisRound = true;
              }
            } on RemoteRejected catch (e) {
              await _dropRow(row, 'rejected: ${e.reason}');
              erroredThisRound = true;
            } catch (e) {
              await _db.outboxDao.markFailed(row.seq, e.toString());
              failedSeqs.add(row.seq);
              failedRowKeys.add(rowKey);
              worstFailedAttempts = max(worstFailedAttempts, row.attempts + 1);
            }
          }
        }
      }
    } finally {
      _draining = false;
    }
    if (failedSeqs.isNotEmpty) {
      _scheduleRetry(worstFailedAttempts);
    }
    final stillPending = await _db.outboxDao.pending(limit: 1);
    if (stillPending.isNotEmpty) {
      _setStatus(SyncStatus.pending);
    } else if (erroredThisRound) {
      _setStatus(SyncStatus.error);
    } else {
      // A fully successful drain: nothing left pending, nothing dropped
      // this round. Whatever rejection was outstanding no longer is.
      _lastRejectionMessage = null;
      _setStatus(SyncStatus.idle);
    }
  }

  /// Makes the server's answer to our own UPDATE the source of truth
  /// locally: applies the full updated row (merged with any patches for the
  /// row still pending, forced past the `updated_at` check, since the
  /// server's value equals the local one). Never enqueues; a failure here
  /// is harmless, the next pull/echo converges the row.
  Future<void> _applyUpdateResponse(
    OutboxRow row,
    Map<String, Object?>? updated,
  ) async {
    if (updated == null) return;
    try {
      await applyRemote(
        RemoteChange(
          tableName: row.targetTable,
          rowId: row.rowId,
          row: updated,
          updatedAt: DateTime.parse(updated['updated_at']! as String).toUtc(),
        ),
        force: true,
      );
    } catch (e) {
      debugPrint('SyncEngine: applying update response failed: $e');
    }
  }

  /// Sends [row]. `applied` is false only when an update found no remote
  /// row; [updatedRow] is the server's row after an update.
  Future<({bool applied, Map<String, Object?>? updatedRow})> _push(
    OutboxRow row,
  ) async {
    final payload = jsonDecode(row.payload) as Map<String, Object?>;
    if (row.op == OutboxOp.update) {
      final updated = await _remote.update(row.targetTable, payload);
      return (applied: updated != null, updatedRow: updated);
    }
    if (row.op == OutboxOp.delete) {
      final deletedAtRaw = payload['deleted_at'] as String?;
      final deletedAt = deletedAtRaw != null
          ? DateTime.parse(deletedAtRaw).toUtc()
          : _clock.now();
      await _remote.delete(row.targetTable, row.rowId, deletedAt);
    } else {
      await _remote.upsert(row.targetTable, payload);
    }
    return (applied: true, updatedRow: null);
  }

  /// Permanently removes [row] from the outbox without sending it,
  /// recording and logging why.
  Future<void> _dropRow(OutboxRow row, String reason) async {
    await _db.outboxDao.markDone(row.seq);
    _lastRejectionMessage = '${row.targetTable}/${row.rowId}: $reason';
    debugPrint(
      'SyncEngine: dropped outbox row table=${row.targetTable} '
      'rowId=${row.rowId} seq=${row.seq}: $reason',
    );
    // Table + row id only — never the row payload, which may hold list/
    // finance/calendar content.
    AppLogger.warn(
      'sync: dropped outbox row',
      data: {'table': row.targetTable, 'rowId': row.rowId},
    );
  }

  void _scheduleRetry(int attempts) {
    _retryTimer?.cancel();
    final delay = Duration(seconds: min(pow(2, attempts).toInt(), 300));
    _lastScheduledRetryDelay = delay;
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      drain();
    });
  }

  void _setStatus(SyncStatus value) {
    if (_status == value) return;
    _status = value;
    _statusController.add(value);
  }
}
