import 'package:drift/drift.dart';

import '../app_database.dart';
import '../converters.dart';
import '../remote_json.dart';
import '../tables/attachments.dart';
import '../tables/categories.dart';
import '../tables/transactions.dart';

part 'attachments_dao.g.dart';

/// One live receipt photo joined with its parent transaction and optional
/// category. Used by the receipt archive.
typedef ReceiptAttachmentRow = ({
  AttachmentRow attachment,
  TransactionRow transaction,
  CategoryRow? category,
});

/// One live expense with a warranty end date, joined with its optional
/// category. Used by the receipt archive and `WarrantyReminderScheduler`.
typedef WarrantyTransactionRow = ({
  TransactionRow transaction,
  CategoryRow? category,
});

/// Reads and writes [Attachments]. [AttachmentRow.localPath] is device-only
/// and excluded from `toRemoteJson()`: [setLocalPath] never enqueues, and
/// [applyRemote] preserves the local path already on disk for that row.
@DriftAccessor(tables: [Attachments, Transactions, Categories])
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

  /// Every live receipt photo for [partnershipId] whose parent transaction is
  /// also live (not soft-deleted and not a 1.0 settlement), joined with its
  /// transaction and optional category, newest transaction first.
  Stream<List<ReceiptAttachmentRow>> watchTransactionReceipts(
    String partnershipId,
  ) {
    final query =
        select(attachments).join([
            innerJoin(
              transactions,
              transactions.id.equalsExp(attachments.parentId),
            ),
            leftOuterJoin(
              categories,
              categories.id.equalsExp(transactions.categoryId),
            ),
          ])
          ..where(
            attachments.partnershipId.equals(partnershipId) &
                attachments.parentType.equalsValue(
                  AttachmentParent.transaction,
                ) &
                attachments.deletedAt.isNull() &
                transactions.partnershipId.equals(partnershipId) &
                transactions.deletedAt.isNull() &
                transactions.type.equalsValue(TransactionType.settlement).not(),
          )
          ..orderBy([
            OrderingTerm.desc(transactions.occurredOn),
            OrderingTerm.desc(transactions.createdAt),
            OrderingTerm.asc(attachments.position),
          ]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            attachment: row.readTable(attachments),
            transaction: row.readTable(transactions),
            category: row.readTableOrNull(categories),
          ),
      ],
    );
  }

  JoinedSelectStatement<HasResultSet, dynamic> _warrantyQuery(
    String partnershipId,
  ) {
    return select(transactions).join([
        leftOuterJoin(
          categories,
          categories.id.equalsExp(transactions.categoryId),
        ),
      ])
      ..where(
        transactions.partnershipId.equals(partnershipId) &
            transactions.deletedAt.isNull() &
            transactions.warrantyUntil.isNotNull() &
            transactions.type.equalsValue(TransactionType.expense),
      )
      ..orderBy([
        OrderingTerm.asc(transactions.warrantyUntil),
        OrderingTerm.desc(transactions.occurredOn),
      ]);
  }

  /// Every live expense with a warranty end date in [partnershipId], joined
  /// with its optional category, soonest-expiring first.
  Stream<List<WarrantyTransactionRow>> watchWarrantyTransactions(
    String partnershipId,
  ) {
    return _warrantyQuery(partnershipId).watch().map(_mapWarrantyRows);
  }

  /// One-shot version of [watchWarrantyTransactions].
  Future<List<WarrantyTransactionRow>> getWarrantyTransactions(
    String partnershipId,
  ) async {
    final rows = await _warrantyQuery(partnershipId).get();
    return _mapWarrantyRows(rows);
  }

  List<WarrantyTransactionRow> _mapWarrantyRows(List<TypedResult> rows) => [
    for (final row in rows)
      (
        transaction: row.readTable(transactions),
        category: row.readTableOrNull(categories),
      ),
  ];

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
