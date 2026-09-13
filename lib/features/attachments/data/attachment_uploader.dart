import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/sync/attachment_storage.dart';
import '../../../core/util/clock.dart';

/// The delay before retrying the [attempt]-th failed upload. A named
/// typedef (rather than an inline function type) because `injectable`'s
/// code generator cannot resolve an anonymous function-typed constructor
/// parameter.
typedef UploadBackoff = Duration Function(int attempt);

/// Default retry backoff for a failed upload: 5s, 30s, then 5min for every
/// attempt after that — same shape as `SyncEngine`'s retry, just with
/// fixed steps instead of exponential backoff (there are far fewer
/// attachments in flight than outbox rows).
Duration _defaultBackoff(int attempt) {
  if (attempt <= 1) return const Duration(seconds: 5);
  if (attempt == 2) return const Duration(seconds: 30);
  return const Duration(minutes: 5);
}

/// Uploads locally-added photo attachments — rows with a `localPath` but
/// no `storagePath` yet, `AttachmentsDao.watchPending` — to
/// `<partnershipId>/<parentId>/<id>.jpg` in the `attachments` Storage
/// bucket ([AttachmentStorage]), one at a time, then marks each uploaded.
/// Runs alongside `SyncEngine`: `SessionCubit` calls [start] right after
/// `syncEngine.start` and [stop] together with `syncEngine.stop`.
@lazySingleton
class AttachmentUploader {
  AttachmentUploader(
    this._db,
    this._storage,
    this._current,
    this._clock, {
    @ignoreParam this._backoff = _defaultBackoff,
  });

  final AppDatabase _db;
  final AttachmentStorage _storage;
  final CurrentPartnership _current;
  final Clock _clock;
  final UploadBackoff _backoff;

  StreamSubscription<Object?>? _pendingSub;
  Timer? _retryTimer;
  bool _started = false;
  bool _draining = false;
  int _attempt = 0;

  /// Ids of rows that failed this round and are waiting on [_retryTimer].
  /// A successful upload elsewhere in the round changes what
  /// `watchPending` sees and re-triggers [_drain] reactively; without this
  /// set that reactive drain would retry a failed row immediately,
  /// skipping the backoff.
  final Set<String> _backingOff = {};

  /// Subscribes to `AttachmentsDao.watchPending` and starts draining
  /// whatever is already pending. Idempotent: a second call while already
  /// started does nothing.
  void start() {
    if (_started) return;
    _started = true;
    _pendingSub = _db.attachmentsDao.watchPending().listen((_) {
      unawaited(_drain());
    });
  }

  /// Cancels the subscription and any scheduled retry.
  ///
  /// Deliberately does not `await` `_pendingSub?.cancel()`: it wraps a
  /// drift "watch" query (`AttachmentsDao.watchPending`), and awaiting a
  /// drift watch-query subscription's cancellation can hang forever in a
  /// widget test — see the matching comment on `SyncEngine.stop`. Nothing
  /// here depends on the cancellation having actually finished.
  Future<void> stop() async {
    unawaited(_pendingSub?.cancel());
    _pendingSub = null;
    _retryTimer?.cancel();
    _retryTimer = null;
    _started = false;
    _draining = false;
    _attempt = 0;
    _backingOff.clear();
  }

  /// Drains one full round of [AttachmentsDao.pendingUploads]: a row whose
  /// local file is gone is marked unrecoverable and skipped (never
  /// retried), and a row whose upload throws is set aside so the *rest* of
  /// the round still runs — one bad row must never head-of-line-block the
  /// others. Any set-aside rows are retried together after one backoff.
  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    try {
      final pending = await _db.attachmentsDao.pendingUploads();
      final batch = pending.where((r) => !_backingOff.contains(r.id));
      if (batch.isEmpty) return;

      final failures = <AttachmentRow>[];
      for (final row in batch) {
        if (!_hasLocalFile(row)) {
          await _db.attachmentsDao.markUnrecoverable(row.id, _clock.now());
          continue;
        }
        try {
          await _uploadOne(row);
        } catch (_) {
          failures.add(row);
        }
      }

      if (failures.isEmpty) {
        _attempt = 0;
      } else {
        _attempt++;
        _backingOff.addAll(failures.map((r) => r.id));
        _scheduleRetry();
      }
    } finally {
      _draining = false;
    }
  }

  bool _hasLocalFile(AttachmentRow row) {
    final path = row.localPath;
    return path != null && File(path).existsSync();
  }

  Future<void> _uploadOne(AttachmentRow row) async {
    final String partnershipId = _current.requirePartnershipId();
    final String path = '$partnershipId/${row.parentId}/${row.id}.jpg';
    await _storage.upload(path, File(row.localPath!));
    await _db.attachmentsDao.markUploaded(row.id, path, _clock.now());
  }

  void _scheduleRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(_backoff(_attempt), () {
      _retryTimer = null;
      _backingOff.clear();
      unawaited(_drain());
    });
  }
}
