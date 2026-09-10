import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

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
  SyncEngine(this._db, this._remote, this._clock);

  final AppDatabase _db;
  final RemoteStore _remote;
  final Clock _clock;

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
  ];

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();
  SyncStatus _status = SyncStatus.idle;

  /// idle when the outbox is empty and no rejection is outstanding,
  /// pending while rows wait in the outbox, error after a rejection until
  /// the next drain ends with an empty outbox and no new rejection.
  Stream<SyncStatus> get status => _statusController.stream;

  bool _draining = false;
  bool _started = false;
  StreamSubscription<RemoteChange>? _changesSub;
  StreamSubscription<int>? _pendingCountSub;
  int _lastPendingCount = 0;
  Timer? _debounceTimer;
  Timer? _retryTimer;

  /// Set whenever a retry is scheduled after a retryable failure; cleared
  /// when the timer fires or [stop] cancels it. Lets tests assert a retry
  /// was scheduled, with what delay, without waiting for it to fire.
  @visibleForTesting
  Duration? get lastScheduledRetryDelay => _lastScheduledRetryDelay;
  Duration? _lastScheduledRetryDelay;

  @visibleForTesting
  bool get retryScheduled => _retryTimer != null;

  /// Pulls everything since the last sync, subscribes to live remote
  /// changes and starts draining the outbox. Idempotent: a second call
  /// while already started does nothing.
  Future<void> start(String partnershipId) async {
    if (_started) return;
    _started = true;

    await pullAll(partnershipId);

    _changesSub = _remote.changes(partnershipId).listen((change) {
      applyRemote(change);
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

    await drain();
  }

  /// Cancels live subscriptions and any pending retry/debounce timer.
  /// Does not change [status]: the last known state stays valid.
  Future<void> stop() async {
    await _changesSub?.cancel();
    _changesSub = null;
    await _pendingCountSub?.cancel();
    _pendingCountSub = null;
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _started = false;
  }

  /// Processes up to 50 outbox rows in seq order. Re-entrant calls (a
  /// drain already running) return immediately without doing anything.
  Future<void> drain() async {
    if (_draining) return;
    _draining = true;
    var rejectedThisRound = false;
    try {
      final rows = await _db.outboxDao.pending(limit: 50);
      if (rows.isNotEmpty) {
        _setStatus(SyncStatus.pending);
      }
      for (final row in rows) {
        try {
          await _push(row);
          await _db.outboxDao.markDone(row.seq);
        } on RemoteRejected catch (e) {
          await _db.outboxDao.markDone(row.seq);
          rejectedThisRound = true;
          debugPrint('SyncEngine: dropped rejected outbox row: ${e.reason}');
        } catch (e) {
          await _db.outboxDao.markFailed(row.seq, e.toString());
          _scheduleRetry(row.attempts + 1);
          return;
        }
      }
    } finally {
      _draining = false;
    }
    final stillPending = await _db.outboxDao.pending(limit: 1);
    if (stillPending.isNotEmpty) {
      _setStatus(SyncStatus.pending);
    } else if (rejectedThisRound) {
      _setStatus(SyncStatus.error);
    } else {
      _setStatus(SyncStatus.idle);
    }
  }

  Future<void> _push(OutboxRow row) async {
    final payload = jsonDecode(row.payload) as Map<String, Object?>;
    if (row.op == OutboxOp.delete) {
      final deletedAtRaw = payload['deleted_at'] as String?;
      final deletedAt = deletedAtRaw != null
          ? DateTime.parse(deletedAtRaw).toUtc()
          : _clock.now();
      await _remote.delete(row.targetTable, row.rowId, deletedAt);
    } else {
      await _remote.upsert(row.targetTable, payload);
    }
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
