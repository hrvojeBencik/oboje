import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> clearOutbox() async {
    for (final row in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(row.seq);
    }
  }

  AttachmentsCompanion companion(
    String id, {
    int position = 0,
    String? storagePath,
    String? localPath,
  }) {
    return AttachmentsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      parentType: AttachmentParent.listItem,
      parentId: 'item1',
      width: 100,
      height: 100,
      position: position,
      storagePath: Value(storagePath),
      localPath: Value(localPath),
    );
  }

  group('AttachmentsDao.insertLocal', () {
    test('writes the row and enqueues one upsert', () async {
      await db.attachmentsDao.insertLocal(
        companion('a1', localPath: '/tmp/a1.jpg'),
      );

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows, hasLength(1));
      expect(rows.single.localPath, '/tmp/a1.jpg');

      final pending = await db.outboxDao.pending();
      expect(pending, hasLength(1));
      expect(pending.single.targetTable, 'attachments');
      expect(pending.single.rowId, 'a1');
      expect(pending.single.op, OutboxOp.upsert);
    });
  });

  group('AttachmentsDao.watchForParent', () {
    test('orders by position and excludes soft-deleted rows', () async {
      await db.attachmentsDao.insertLocal(companion('a', position: 1));
      await db.attachmentsDao.insertLocal(companion('b', position: 0));
      await db.attachmentsDao.insertLocal(companion('c', position: 2));
      await db.attachmentsDao.softDelete('c', now);

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;

      expect(rows.map((e) => e.id).toList(), ['b', 'a']);
    });
  });

  group('AttachmentsDao.setLocalPath', () {
    test('writes the column without enqueuing anything', () async {
      await db.attachmentsDao.insertLocal(companion('a1'));
      await clearOutbox();

      await db.attachmentsDao.setLocalPath('a1', '/tmp/a1.jpg');

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows.single.localPath, '/tmp/a1.jpg');
      expect(await db.outboxDao.pending(), isEmpty);
    });
  });

  group('AttachmentsDao.markUploaded', () {
    test('writes storagePath and enqueues one update patch', () async {
      await db.attachmentsDao.insertLocal(
        companion('a1', localPath: '/tmp/a1.jpg'),
      );
      await clearOutbox();

      await db.attachmentsDao.markUploaded('a1', 'remote/a1.jpg', now);

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows.single.storagePath, 'remote/a1.jpg');

      final pending = await db.outboxDao.pending();
      expect(pending, hasLength(1));
      expect(pending.single.op, OutboxOp.update);
    });
  });

  group('AttachmentsDao.softDelete', () {
    test('soft-deletes the row and enqueues one delete', () async {
      await db.attachmentsDao.insertLocal(companion('a1'));
      await clearOutbox();

      await db.attachmentsDao.softDelete('a1', now);

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows, isEmpty);

      final pending = await db.outboxDao.pending();
      expect(pending, hasLength(1));
      expect(pending.single.op, OutboxOp.delete);
    });
  });

  group('AttachmentsDao.pendingUploads', () {
    test('returns only rows with a local file and no storagePath and no '
        'deletedAt', () async {
      await db.attachmentsDao.insertLocal(
        companion('uploaded', localPath: '/tmp/u.jpg', storagePath: 'r/u.jpg'),
      );
      await db.attachmentsDao.insertLocal(
        companion('waiting', localPath: '/tmp/w.jpg'),
      );
      await db.attachmentsDao.insertLocal(companion('no-file'));
      await db.attachmentsDao.insertLocal(
        companion('deleted', localPath: '/tmp/d.jpg'),
      );
      await db.attachmentsDao.softDelete('deleted', now);

      final pending = await db.attachmentsDao.pendingUploads();

      expect(pending.map((e) => e.id).toList(), ['waiting']);
    });
  });

  group('AttachmentsDao.watchPending', () {
    test(
      'emits whenever the set of rows waiting to be uploaded changes',
      () async {
        final emissions = <List<String>>[];
        final sub = db.attachmentsDao.watchPending().listen(
          (rows) => emissions.add(rows.map((r) => r.id).toList()),
        );
        addTearDown(sub.cancel);

        await db.attachmentsDao.insertLocal(
          companion('done', storagePath: 'r/done.jpg'),
        );
        await pumpEventQueue();
        await db.attachmentsDao.insertLocal(
          companion('a', localPath: '/tmp/a.jpg'),
        );
        await pumpEventQueue();
        await db.attachmentsDao.markUploaded('a', 'r/a.jpg', now);
        await pumpEventQueue();

        expect(emissions, <List<String>>[
          [],
          ['a'],
          [],
        ]);
      },
    );
  });

  group('AttachmentsDao.getForParent', () {
    test('returns every non-deleted row for the parent, any order', () async {
      await db.attachmentsDao.insertLocal(companion('a', position: 0));
      await db.attachmentsDao.insertLocal(companion('b', position: 1));
      await db.attachmentsDao.insertLocal(companion('c', position: 2));
      await db.attachmentsDao.softDelete('c', now);

      final rows = await db.attachmentsDao.getForParent(
        AttachmentParent.listItem,
        'item1',
      );

      expect(rows.map((e) => e.id).toSet(), {'a', 'b'});
    });
  });

  group('AttachmentsDao.applyRemote', () {
    test('inserts a new row as-is', () async {
      await db.attachmentsDao.applyRemote(
        AttachmentRow(
          id: 'a1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          parentType: AttachmentParent.listItem,
          parentId: 'item1',
          storagePath: 'remote/a1.jpg',
          localPath: null,
          width: 100,
          height: 100,
          position: 0,
        ),
      );

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows.single.storagePath, 'remote/a1.jpg');
      expect(rows.single.localPath, isNull);
      expect(await db.outboxDao.pending(), isEmpty);
    });

    test('only overwrites with a strictly newer updatedAt, preserves the '
        'existing local_path, and never enqueues', () async {
      await db.attachmentsDao.insertLocal(
        companion('a1', localPath: '/tmp/a1.jpg'),
      );
      await clearOutbox();

      final older = AttachmentRow(
        id: 'a1',
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now.subtract(const Duration(days: 1)),
        deletedAt: null,
        parentType: AttachmentParent.listItem,
        parentId: 'item1',
        storagePath: 'stale/a1.jpg',
        localPath: null,
        width: 100,
        height: 100,
        position: 0,
      );
      await db.attachmentsDao.applyRemote(older);

      var rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows.single.storagePath, isNull);

      final newer = older.copyWith(
        storagePath: const Value('fresh/a1.jpg'),
        updatedAt: now.add(const Duration(days: 1)),
      );
      await db.attachmentsDao.applyRemote(newer);

      rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows.single.storagePath, 'fresh/a1.jpg');
      // local_path was never present in the remote row: it must survive.
      expect(rows.single.localPath, '/tmp/a1.jpg');

      expect(await db.outboxDao.pending(), isEmpty);
    });
  });
}
