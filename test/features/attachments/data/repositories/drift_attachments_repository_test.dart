import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_attachment_storage.dart';
import 'package:twogether_app/core/testing/fake_photo_picker.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/attachments/data/attachment_files.dart';
import 'package:twogether_app/features/attachments/data/mappers/attachment_mappers.dart';
import 'package:twogether_app/features/attachments/data/repositories/drift_attachments_repository.dart';
import 'package:twogether_app/features/attachments/domain/entities/attachment.dart';

void main() {
  // `addFromPicker` calls `decodeImageFromList` (`dart:ui` via
  // `PaintingBinding`), which needs a Flutter binding even though these
  // are plain `test()`s with nothing to pump.
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late CurrentPartnership current;
  late FakePhotoPicker picker;
  late FakeAttachmentStorage storage;
  late Directory tempDir;
  late DriftAttachmentsRepository repository;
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
    picker = FakePhotoPicker();
    storage = FakeAttachmentStorage();
    tempDir = await Directory.systemTemp.createTemp('attachments_repo_test_');
    final files = AttachmentFiles(dirProvider: () async => tempDir);
    repository = DriftAttachmentsRepository(
      db,
      files,
      picker,
      storage,
      current,
      FixedClock(now),
    );
  });

  tearDown(() async {
    await db.close();
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
  });

  group('addFromPicker', () {
    test('copies the picked file, inserts a local row with no storagePath, '
        'and enqueues an outbox upsert', () async {
      final Attachment? attachment = await repository.addFromPicker(
        'item1',
        fromCamera: true,
      );

      expect(attachment, isNotNull);
      expect(attachment!.parentId, 'item1');
      expect(attachment.storagePath, isNull);
      expect(attachment.localPath, isNotNull);
      expect(await File(attachment.localPath!).exists(), isTrue);
      expect(picker.lastSource, ImageSource.camera);

      final rows = await db.attachmentsDao.getForParent(
        AttachmentParent.listItem,
        'item1',
      );
      expect(rows, hasLength(1));
      expect(rows.single.localPath, attachment.localPath);
      expect(rows.single.storagePath, isNull);
      expect(rows.single.width, greaterThan(0));
      expect(rows.single.height, greaterThan(0));

      final pending = await db.outboxDao.pending();
      expect(pending, hasLength(1));
      expect(pending.single.targetTable, 'attachments');
      expect(pending.single.op, OutboxOp.upsert);
    });

    test('returns null and writes nothing when the user cancels', () async {
      picker.cancelNext();

      final Attachment? attachment = await repository.addFromPicker(
        'item1',
        fromCamera: false,
      );

      expect(attachment, isNull);
      expect(
        await db.attachmentsDao.getForParent(
          AttachmentParent.listItem,
          'item1',
        ),
        isEmpty,
      );
    });

    test('assigns increasing positions across successive photos', () async {
      final a = await repository.addFromPicker('item1', fromCamera: false);
      final b = await repository.addFromPicker('item1', fromCamera: false);

      expect(a!.position, 0);
      expect(b!.position, 1);
    });
  });

  group('remove', () {
    test('soft-deletes the row', () async {
      final attachment = (await repository.addFromPicker(
        'item1',
        fromCamera: false,
      ))!;

      await repository.remove(attachment.id);

      final rows = await db.attachmentsDao.getForParent(
        AttachmentParent.listItem,
        'item1',
      );
      expect(rows, isEmpty);
    });
  });

  group('fileFor', () {
    test('returns the local file directly without touching storage', () async {
      final attachment = (await repository.addFromPicker(
        'item1',
        fromCamera: false,
      ))!;

      final file = await repository.fileFor(attachment);

      expect(file?.path, attachment.localPath);
      expect(storage.uploads, isEmpty);
    });

    test('a remote-only attachment downloads once, caches the file and sets '
        'local_path; a second call with the refreshed row does not download '
        'again', () async {
      await storage.upload('p1/item1/remote.jpg', await _tempFile(tempDir));
      await db.attachmentsDao.applyRemote(
        AttachmentRow(
          id: 'remote',
          partnershipId: 'p1',
          createdBy: 'u2',
          createdAt: now,
          updatedAt: now,
          deletedAt: null,
          parentType: AttachmentParent.listItem,
          parentId: 'item1',
          storagePath: 'p1/item1/remote.jpg',
          localPath: null,
          width: 10,
          height: 10,
          position: 0,
        ),
      );
      final remoteOnly = (await db.attachmentsDao.getForParent(
        AttachmentParent.listItem,
        'item1',
      )).single.toEntity();

      final File? first = await repository.fileFor(remoteOnly);

      expect(first, isNotNull);
      expect(await first!.exists(), isTrue);
      expect(storage.downloads.length, 1);

      final refreshed = (await db.attachmentsDao.getForParent(
        AttachmentParent.listItem,
        'item1',
      )).single.toEntity();
      expect(refreshed.localPath, isNotNull);

      final File? second = await repository.fileFor(refreshed);

      expect(second?.path, first.path);
      expect(storage.downloads.length, 1);
    });

    test('returns null for an attachment with neither a local nor a remote '
        'file', () async {
      const attachment = Attachment(
        id: 'ghost',
        parentType: AttachmentParent.listItem,
        parentId: 'item1',
        width: 1,
        height: 1,
        position: 0,
      );

      expect(await repository.fileFor(attachment), isNull);
    });
  });
}

Future<File> _tempFile(Directory dir) async {
  final file = File('${dir.path}/source.bin');
  await file.writeAsBytes([1, 2, 3]);
  return file;
}
