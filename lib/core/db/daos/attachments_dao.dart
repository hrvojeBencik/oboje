import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/attachments.dart';

part 'attachments_dao.g.dart';

/// Reads and writes [Attachments]. [AttachmentRow.localPath] is device-only
/// and excluded from `toRemoteJson()`: [setLocalPath] never enqueues, and
/// [applyRemote] preserves the local path already on disk for that row.
@DriftAccessor(tables: [Attachments])
class AttachmentsDao extends DatabaseAccessor<AppDatabase>
    with _$AttachmentsDaoMixin {
  AttachmentsDao(super.db);

  /// Attachments for [parentId] of [type], ordered by position, excluding soft-deleted.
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

  /// Ids of every [type] parent in [partnershipId] that has at least one
  /// live (not soft-deleted) attachment, live. Drives the paperclip
  /// indicator on transaction rows.
  Stream<Set<String>> watchParentIdsWithAttachments(
    AttachmentParent type,
    String partnershipId,
  ) {
    final query = selectOnly(attachments, distinct: true)
      ..addColumns([attachments.parentId])
      ..where(
        attachments.parentType.equalsValue(type) &
            attachments.partnershipId.equals(partnershipId) &
            attachments.deletedAt.isNull(),
      );
    return query.watch().map(
      (rows) => {for (final r in rows) r.read(attachments.parentId)!},
    );
  }

  /// One-shot lookup of every [type] parent id in [partnershipId] with at
  /// least one live attachment. Used by CSV export instead of `.watch().first`.
  Future<Set<String>> getParentIdsWithAttachments(
    AttachmentParent type,
    String partnershipId,
  ) async {
    final query = selectOnly(attachments, distinct: true)
      ..addColumns([attachments.parentId])
      ..where(
        attachments.parentType.equalsValue(type) &
            attachments.partnershipId.equals(partnershipId) &
            attachments.deletedAt.isNull(),
      );
    final rows = await query.get();
    return {for (final r in rows) r.read(attachments.parentId)!};
  }

  /// Writes [c] and enqueues an upsert of the resulting row.
  Future<void> insertLocal(AttachmentsCompanion c) async {
    await transaction(() async {
      final before = await (select(
        attachments,
      )..where((t) => t.id.equals(c.id.value))).getSingleOrNull();
      await into(attachments).insertOnConflictUpdate(c);
      final row = await (select(
        attachments,
      )..where((t) => t.id.equals(c.id.value))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'attachments',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Records that [id] finished uploading to [storagePath], enqueues an upsert.
  Future<void> markUploaded(String id, String storagePath, DateTime now) async {
    await transaction(() async {
      final before = await (select(
        attachments,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      await (update(attachments)..where((t) => t.id.equals(id))).write(
        AttachmentsCompanion(
          storagePath: Value(storagePath),
          updatedAt: Value(now),
        ),
      );
      final row = await (select(
        attachments,
      )..where((t) => t.id.equals(id))).getSingle();
      await db.outboxDao.enqueueWrite(
        tableName: 'attachments',
        rowId: row.id,
        before: before?.toRemoteJson(),
        after: row.toRemoteJson(),
      );
    });
  }

  /// Records the device-local file path for [id]. Device-only: never enqueues.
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

  /// Soft-deletes every live attachment of [parentId] of [type] and
  /// enqueues each deletion: what deleting the parent (or discarding an
  /// unsaved draft) does to its photos.
  Future<void> softDeleteForParent(
    AttachmentParent type,
    String parentId,
    DateTime now,
  ) async {
    await transaction(() async {
      final rows = await getForParent(type, parentId);
      for (final row in rows) {
        await softDelete(row.id, now);
      }
    });
  }

  /// Moves every live attachment of [fromParentId] to [toParentId] (same
  /// [type]) and enqueues an upsert for each. Used when photos were
  /// attached to a not-yet-saved transaction under a provisional id.
  Future<void> reparent(
    AttachmentParent type,
    String fromParentId,
    String toParentId,
    DateTime now,
  ) async {
    await transaction(() async {
      final rows = await getForParent(type, fromParentId);
      for (final before in rows) {
        await (update(attachments)..where((t) => t.id.equals(before.id))).write(
          AttachmentsCompanion(
            parentId: Value(toParentId),
            updatedAt: Value(now),
          ),
        );
        final row = await (select(
          attachments,
        )..where((t) => t.id.equals(before.id))).getSingle();
        await db.outboxDao.enqueueWrite(
          tableName: 'attachments',
          rowId: row.id,
          before: before.toRemoteJson(),
          after: row.toRemoteJson(),
        );
      }
    });
  }

  /// [id]'s local file is missing and will never upload: [softDelete] it
  /// instead of blocking `AttachmentUploader` on it forever.
  Future<void> markUnrecoverable(String id, DateTime now) =>
      softDelete(id, now);

  /// Rows with a local file but not yet uploaded (not soft-deleted): what
  /// `AttachmentUploader` polls.
  Future<List<AttachmentRow>> pendingUploads() {
    return (select(attachments)..where(
          (t) =>
              t.storagePath.isNull() &
              t.localPath.isNotNull() &
              t.deletedAt.isNull(),
        ))
        .get();
  }

  /// Live version of [pendingUploads]; used to know when to (re)drain.
  Stream<List<AttachmentRow>> watchPending() {
    return (select(attachments)..where(
          (t) =>
              t.storagePath.isNull() &
              t.localPath.isNotNull() &
              t.deletedAt.isNull(),
        ))
        .watch();
  }

  /// One-shot lookup of every attachment for [parentId] of [type], excluding
  /// soft-deleted (see `ListsDao.getList` for why this beats
  /// `watchForParent(...).first`).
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

  /// Applies an incoming remote attachment (last-write-wins), preserving
  /// whatever [AttachmentRow.localPath] is stored locally. Never enqueues.
  Future<void> applyRemote(AttachmentRow row, {bool force = false}) async {
    final existing = await (select(
      attachments,
    )..where((t) => t.id.equals(row.id))).getSingleOrNull();
    if (!force &&
        existing != null &&
        !row.updatedAt.isAfter(existing.updatedAt)) {
      return;
    }
    await into(attachments).insertOnConflictUpdate(
      row.copyWith(localPath: Value(existing?.localPath)),
    );
  }
}
