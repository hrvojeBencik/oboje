import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/attachments.dart';

part 'attachments_dao.g.dart';

/// Reads and writes [Attachments]. [AttachmentRow.localPath] is a
/// device-only column excluded from `toRemoteJson()`: writing it alone
/// ([setLocalPath]) never enqueues, and [applyRemote] always preserves
/// whatever local path is already on disk for that row.
@DriftAccessor(tables: [Attachments])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  AttachmentsDao(super.db);

  /// Attachments for [parentId] of [type], ordered by position, excluding
  /// soft-deleted.
  Stream<List<AttachmentRow>> watchForParent(
    AttachmentParent type,
    String parentId,
  ) {
    return (select(attachments)
          ..where(
            (t) =>
                t.parentType.equalsValue(type) &
                t.parentId.equals(parentId) &
                t.deletedAt.isNull(),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .watch();
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> insertLocal(AttachmentsCompanion c) async {
    await transaction(() async {
      await into(attachments).insertOnConflictUpdate(c);
      final row = await (select(
        attachments,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'attachments',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Records that the file for [id] finished uploading to [storagePath]
  /// and enqueues an upsert of the resulting row.
  Future<void> markUploaded(String id, String storagePath, DateTime now) async {
    await transaction(() async {
      await (update(attachments)..where((t) => t.id.equals(id))).write(
        AttachmentsCompanion(
          storagePath: Value(storagePath),
          updatedAt: Value(now),
        ),
      );
      final row = await (select(
        attachments,
      )..where((t) => t.id.equals(id))).getSingle();
      await db.outboxDao.enqueue(
        tableName: 'attachments',
        rowId: row.id,
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );
    });
  }

  /// Records the device-local file path for [id]. `local_path` is
  /// device-only, so this never enqueues.
  Future<void> setLocalPath(String id, String path) {
    return (update(attachments)..where((t) => t.id.equals(id))).write(
      AttachmentsCompanion(localPath: Value(path)),
    );
  }

  /// Soft-deletes the attachment with [id] and enqueues the deletion.
  Future<void> softDelete(String id, DateTime now) async {
    await transaction(() async {
      await (update(attachments)..where((t) => t.id.equals(id))).write(
        AttachmentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await db.outboxDao.enqueue(
        tableName: 'attachments',
        rowId: id,
        op: OutboxOp.delete,
        payload: {'id': id, 'deleted_at': now.toUtc().toIso8601String()},
      );
    });
  }

  /// Attachments that have a local file copied but have not been uploaded
  /// (and are not soft-deleted): what `AttachmentUploader` polls.
  Future<List<AttachmentRow>> pendingUploads() {
    return (select(attachments)..where(
          (t) =>
              t.storagePath.isNull() &
              t.localPath.isNotNull() &
              t.deletedAt.isNull(),
        ))
        .get();
  }

  /// Live version of [pendingUploads]: emits whenever the set of rows
  /// waiting to be uploaded changes. `AttachmentUploader` subscribes to
  /// this to know when to (re)drain, then reads the current batch via
  /// [pendingUploads].
  Stream<List<AttachmentRow>> watchPending() {
    return (select(attachments)..where(
          (t) =>
              t.storagePath.isNull() &
              t.localPath.isNotNull() &
              t.deletedAt.isNull(),
        ))
        .watch();
  }

  /// One-shot lookup of every attachment for [parentId] of [type],
  /// excluding soft-deleted. See `ListsDao.getList` for why this is
  /// preferred over `watchForParent(...).first` for a single read.
  Future<List<AttachmentRow>> getForParent(
    AttachmentParent type,
    String parentId,
  ) {
    return (select(attachments)..where(
          (t) =>
              t.parentType.equalsValue(type) &
              t.parentId.equals(parentId) &
              t.deletedAt.isNull(),
        ))
        .get();
  }

  /// Applies an incoming remote attachment with last-write-wins semantics,
  /// preserving whatever [AttachmentRow.localPath] is already stored
  /// locally (it is never present in [row], since it is device-only and
  /// excluded from the wire format). Never enqueues.
  Future<void> applyRemote(AttachmentRow row) async {
    final existing = await (select(
      attachments,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (existing != null && !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(attachments).insertOnConflictUpdate(
      row.copyWith(localPath: Value(existing?.localPath)),
    );
  }
}
