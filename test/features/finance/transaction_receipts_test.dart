import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_attachment_storage.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/attachments/data/attachment_uploader.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  AttachmentsCompanion receipt(
    String id, {
    String parentId = 't1',
    AttachmentParent type = AttachmentParent.transaction,
    String partnershipId = 'p1',
    String? localPath,
  }) => AttachmentsCompanion.insert(
    id: id,
    partnershipId: partnershipId,
    createdBy: 'u1',
    createdAt: now,
    updatedAt: now,
    parentType: type,
    parentId: parentId,
    localPath: Value(localPath),
    width: 10,
    height: 10,
    position: 0,
  );

  Future<void> txn(String id) => db.financeDao.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      amount: 1000,
      type: TransactionType.expense,
      paidBy: Payer.user1,
      occurredOn: now,
    ),
  );

  Future<void> clearOutbox() async {
    for (final row in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(row.seq);
    }
  }

  test('a transaction attachment round-trips through remote JSON', () async {
    await db.attachmentsDao.insertLocal(receipt('a1', localPath: '/tmp/a1'));
    final row = (await db.attachmentsDao.getForParent(
      AttachmentParent.transaction,
      't1',
    )).single;

    final json = row.toRemoteJson();
    expect(json['parent_type'], 'transaction');
    expect(json['parent_id'], 't1');
    expect(json.containsKey('local_path'), isFalse);

    final back = RemoteJson.toAttachmentRow(json);
    expect(back.parentType, AttachmentParent.transaction);
    expect(back.parentId, 't1');
  });

  test('transaction and list-item attachments do not mix', () async {
    await db.attachmentsDao.insertLocal(receipt('a1', parentId: 'x'));
    await db.attachmentsDao.insertLocal(
      receipt('a2', parentId: 'x', type: AttachmentParent.listItem),
    );

    final forTxn = await db.attachmentsDao
        .watchForParent(AttachmentParent.transaction, 'x')
        .first;
    expect(forTxn.map((r) => r.id), ['a1']);
  });

  test('watchParentIdsWithAttachments lists transactions with a live '
      'receipt in the partnership only', () async {
    await db.attachmentsDao.insertLocal(receipt('a1', parentId: 't1'));
    await db.attachmentsDao.insertLocal(receipt('a2', parentId: 't1'));
    await db.attachmentsDao.insertLocal(receipt('a3', parentId: 't2'));
    await db.attachmentsDao.insertLocal(
      receipt('a4', parentId: 't3', partnershipId: 'other'),
    );
    await db.attachmentsDao.insertLocal(
      receipt('a5', parentId: 'item', type: AttachmentParent.listItem),
    );
    await db.attachmentsDao.softDelete('a3', now);

    final ids = await db.attachmentsDao
        .watchParentIdsWithAttachments(AttachmentParent.transaction, 'p1')
        .first;
    expect(ids, {'t1'});
  });

  test('reparent moves provisional receipts and enqueues each', () async {
    await db.attachmentsDao.insertLocal(receipt('a1', parentId: 'draft'));
    await db.attachmentsDao.insertLocal(receipt('a2', parentId: 'draft'));
    await db.attachmentsDao.insertLocal(receipt('a3', parentId: 'other'));
    await clearOutbox();

    await db.attachmentsDao.reparent(
      AttachmentParent.transaction,
      'draft',
      't9',
      now,
    );

    final moved = await db.attachmentsDao.getForParent(
      AttachmentParent.transaction,
      't9',
    );
    expect(moved.map((r) => r.id).toSet(), {'a1', 'a2'});
    expect(
      await db.attachmentsDao.getForParent(
        AttachmentParent.transaction,
        'draft',
      ),
      isEmpty,
    );
    final pending = await db.outboxDao.pending();
    expect(pending.map((p) => p.rowId).toSet(), {'a1', 'a2'});
  });

  group('deleting a transaction', () {
    test('soft-deletes its receipts and enqueues their deletion', () async {
      await txn('t1');
      await txn('t2');
      await db.attachmentsDao.insertLocal(receipt('a1', parentId: 't1'));
      await db.attachmentsDao.insertLocal(receipt('a2', parentId: 't1'));
      await db.attachmentsDao.insertLocal(receipt('a3', parentId: 't2'));
      await clearOutbox();

      await db.financeDao.softDeleteTransaction('t1', now);

      expect(
        await db.attachmentsDao.getForParent(
          AttachmentParent.transaction,
          't1',
        ),
        isEmpty,
      );
      expect(
        (await db.attachmentsDao.getForParent(
          AttachmentParent.transaction,
          't2',
        )).single.id,
        'a3',
      );
      final pending = await db.outboxDao.pending();
      expect(
        pending
            .where((p) => p.targetTable == 'attachments')
            .map((p) => (p.rowId, p.op))
            .toSet(),
        {('a1', OutboxOp.delete), ('a2', OutboxOp.delete)},
      );
      expect(
        pending.where((p) => p.targetTable == 'transactions').single.op,
        OutboxOp.delete,
      );
    });
  });

  test('the uploader stores a transaction receipt under '
      '<partnership>/<transaction>/<id>.jpg', () async {
    final tempDir = await Directory.systemTemp.createTemp('receipt_upload_');
    addTearDown(() => tempDir.delete(recursive: true));
    final file = File('${tempDir.path}/a1.jpg')..writeAsBytesSync([1, 2, 3]);
    await db.attachmentsDao.insertLocal(receipt('a1', localPath: file.path));

    final storage = FakeAttachmentStorage();
    final uploader = AttachmentUploader(
      db,
      storage,
      CurrentPartnership()..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      ),
      FixedClock(now),
    );
    addTearDown(uploader.stop);

    uploader.start();
    // The upload and the write of its storage path go through real file and
    // database IO: wait for the write instead of a fixed number of event-queue
    // turns, which is not enough under a loaded full-suite run.
    final DateTime deadline = DateTime.now().add(const Duration(seconds: 5));
    AttachmentRow row;
    do {
      await pumpEventQueue();
      row = (await db.attachmentsDao.getForParent(
        AttachmentParent.transaction,
        't1',
      )).single;
    } while (row.storagePath == null && DateTime.now().isBefore(deadline));

    expect(storage.uploads, ['p1/t1/a1.jpg']);
    expect(row.storagePath, 'p1/t1/a1.jpg');
  });
}
