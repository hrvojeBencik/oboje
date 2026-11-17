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

  /// Polls [condition] until it holds. The uploader does its work across
  /// real async boundaries (a drift query isolate, real file IO), which
  /// `pumpEventQueue` cannot bound and a fixed `Future.delayed` races
  /// against under load, so each test waits on the state it expects
  /// instead of on wall-clock time.
  Future<void> waitUntil(
    Future<bool> Function() condition, {
    required String description,
  }) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (!await condition()) {
      if (DateTime.now().isAfter(deadline)) {
        fail('timed out waiting for: $description');
      }
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<String?> storagePathOf(String id) async {
    final rows = await db.attachmentsDao.getForParent(
      AttachmentParent.listItem,
      'item1',
    );
    return rows.firstWhere((r) => r.id == id).storagePath;
  }

  test('uploads a pending attachment to <partnership>/<parent>/<id>.jpg, marks '
      'it uploaded and enqueues an outbox update', () async {
    await insertPending('a1');
    await db.outboxDao.markDone((await db.outboxDao.pending()).single.seq);

    uploader.start();
    await waitUntil(
      () async => await storagePathOf('a1') != null,
      description: 'a1 marked uploaded',
    );

    expect(storage.uploads, ['p1/item1/a1.jpg']);
    expect(await storagePathOf('a1'), 'p1/item1/a1.jpg');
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
      await waitUntil(
        () async => storage.uploads.isNotEmpty,
        description: 'first upload attempt',
      );

      // First attempt failed: attempted once, but still pending (no
      // storagePath yet).
      expect(storage.uploads, ['p1/item1/a1.jpg']);
      expect(await storagePathOf('a1'), isNull);

      // The retry fires after the injected backoff and succeeds.
      await waitUntil(
        () async =>
            storage.uploads.length == 2 &&
            await storagePathOf('a1') == 'p1/item1/a1.jpg',
        description: 'retried upload marked uploaded',
      );
      expect(storage.uploads, ['p1/item1/a1.jpg', 'p1/item1/a1.jpg']);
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
    await waitUntil(
      () async => await storagePathOf('a2') != null,
      description: 'a2 uploaded',
    );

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

    // Not retried: a missing file is never set aside for retry, so no
    // retry timer is scheduled and nothing new uploads for a1.
    expect(storage.uploads, ['p1/item1/a2.jpg']);
  });

  test('a failing row does not block the rest of the round: the other row '
      'still uploads and only the failed one is retried', () async {
    await insertPending('a1');
    await insertPending('a2');
    storage.failNextUpload();

    uploader.start();
    // The round is done once a2 is uploaded (a1 failed, a2 still ran).
    await waitUntil(
      () async => await storagePathOf('a2') != null,
      description: 'a2 uploaded in the same round',
    );

    expect(storage.uploads, ['p1/item1/a1.jpg', 'p1/item1/a2.jpg']);
    expect(await storagePathOf('a2'), 'p1/item1/a2.jpg');
    expect(await storagePathOf('a1'), isNull);

    // Only a1 is retried, after the injected backoff.
    await waitUntil(
      () async =>
          storage.uploads.length == 3 &&
          await storagePathOf('a1') == 'p1/item1/a1.jpg',
      description: 'a1 retried and uploaded',
    );

    expect(storage.uploads, [
      'p1/item1/a1.jpg',
      'p1/item1/a2.jpg',
      'p1/item1/a1.jpg',
    ]);
  });
}
