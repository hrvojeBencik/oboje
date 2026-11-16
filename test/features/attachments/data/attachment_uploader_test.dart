import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_attachment_storage.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/attachments/data/attachment_uploader.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late FakeAttachmentStorage storage;
  late Directory tempDir;
  late AttachmentUploader uploader;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() async {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    storage = FakeAttachmentStorage();
    tempDir = await Directory.systemTemp.createTemp(
      'attachment_uploader_test_',
    );
    uploader = AttachmentUploader(
      db,
      storage,
      current,
      FixedClock(now),
      backoff: (attempt) => const Duration(milliseconds: 10),
    );
  });

  tearDown(() async {
    await uploader.stop();
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  Future<File> localFile(String name) async {
    final file = File('${tempDir.path}/$name.jpg');
    await file.writeAsBytes([1, 2, 3]);
    return file;
  }

  Future<void> insertPending(String id) async {
    final file = await localFile(id);
    await db.attachmentsDao.insertLocal(
      AttachmentsCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        parentType: AttachmentParent.listItem,
        parentId: 'item1',
        localPath: Value(file.path),
        width: 10,
        height: 10,
        position: 0,
      ),
    );
  }

  test('uploads a pending attachment to <partnership>/<parent>/<id>.jpg, marks '
      'it uploaded and enqueues an outbox update', () async {
    await insertPending('a1');
    await db.outboxDao.markDone((await db.outboxDao.pending()).single.seq);

    uploader.start();
    await pumpEventQueue();

    expect(storage.uploads, ['p1/item1/a1.jpg']);
    final rows = await db.attachmentsDao.getForParent(
      AttachmentParent.listItem,
      'item1',
    );
    expect(rows.single.storagePath, 'p1/item1/a1.jpg');
    final pending = await db.outboxDao.pending();
    expect(pending, hasLength(1));
    expect(pending.single.op, OutboxOp.update);
  });

  test(
    'a failed upload is retried after the injected backoff and succeeds',
    () async {
      await insertPending('a1');
      storage.failNextUpload();

      uploader.start();
      await pumpEventQueue();

      // First attempt failed: attempted once, but still pending (no
      // storagePath yet).
      expect(storage.uploads, ['p1/item1/a1.jpg']);
      expect(
        (await db.attachmentsDao.getForParent(
          AttachmentParent.listItem,
          'item1',
        )).single.storagePath,
        isNull,
      );

      // Wait past the injected 10ms backoff for the retry to fire.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();

      // Second attempt (the retry) succeeded.
      expect(storage.uploads, ['p1/item1/a1.jpg', 'p1/item1/a1.jpg']);
      expect(
        (await db.attachmentsDao.getForParent(
          AttachmentParent.listItem,
          'item1',
        )).single.storagePath,
        'p1/item1/a1.jpg',
      );
    },
  );

  test(
    'start is idempotent and stop cancels the pending subscription',
    () async {
      uploader.start();
      uploader.start();
      await uploader.stop();

      await insertPending('a1');
      await pumpEventQueue();

      // Stopped: nothing should have been uploaded.
      expect(storage.uploads, isEmpty);
    },
  );

  test('a pending row whose local file is missing is soft-deleted (never '
      'retried) instead of blocking the queue', () async {
    await db.attachmentsDao.insertLocal(
      AttachmentsCompanion.insert(
        id: 'a1',
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        parentType: AttachmentParent.listItem,
        parentId: 'item1',
        localPath: Value('${tempDir.path}/does_not_exist.jpg'),
        width: 10,
        height: 10,
        position: 0,
      ),
    );
    await insertPending('a2');

    uploader.start();
    await pumpEventQueue();

    // a1's file was gone: it never reached storage. a2 still uploaded.
    expect(storage.uploads, ['p1/item1/a2.jpg']);

    final a1 = await (db.select(
      db.attachments,
    )..where((t) => t.id.equals('a1'))).getSingle();
    expect(a1.deletedAt, isNotNull);
    expect(a1.storagePath, isNull);

    final a2 = await (db.select(
      db.attachments,
    )..where((t) => t.id.equals('a2'))).getSingle();
    expect(a2.storagePath, 'p1/item1/a2.jpg');

    // The soft-delete enqueued a delete so the partner's copy vanishes
    // too.
    final pendingOutbox = await db.outboxDao.pending();
    expect(
      pendingOutbox.any((r) => r.rowId == 'a1' && r.op == OutboxOp.delete),
      isTrue,
    );

    // Not retried: waiting past the backoff uploads nothing new for a1.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await pumpEventQueue();
    expect(storage.uploads, ['p1/item1/a2.jpg']);
  });

  test('a failing row does not block the rest of the round: the other row '
      'still uploads and only the failed one is retried', () async {
    await insertPending('a1');
    await insertPending('a2');
    storage.failNextUpload();

    uploader.start();
    await pumpEventQueue();

    // a1's upload failed, but a2 still uploaded in the same round.
    expect(storage.uploads, ['p1/item1/a1.jpg', 'p1/item1/a2.jpg']);
    final rowsAfterRound = await db.attachmentsDao.getForParent(
      AttachmentParent.listItem,
      'item1',
    );
    expect(
      rowsAfterRound.firstWhere((r) => r.id == 'a2').storagePath,
      'p1/item1/a2.jpg',
    );
    expect(rowsAfterRound.firstWhere((r) => r.id == 'a1').storagePath, isNull);

    // Wait past the injected 10ms backoff for the retry to fire.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await pumpEventQueue();

    expect(storage.uploads, [
      'p1/item1/a1.jpg',
      'p1/item1/a2.jpg',
      'p1/item1/a1.jpg',
    ]);
    final rowsAfterRetry = await db.attachmentsDao.getForParent(
      AttachmentParent.listItem,
      'item1',
    );
    expect(
      rowsAfterRetry.firstWhere((r) => r.id == 'a1').storagePath,
      'p1/item1/a1.jpg',
    );
  });
}
