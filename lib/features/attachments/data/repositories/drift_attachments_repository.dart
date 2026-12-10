import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/painting.dart' show decodeImageFromList;
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show AttachmentParent;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/sync/attachment_storage.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/ids.dart';
import '../../domain/entities/attachment.dart';
import '../../domain/repositories/attachments_repository.dart';
import '../attachment_files.dart';
import '../attachments_dao_x.dart';
import '../mappers/attachment_mappers.dart';
import '../photo_picker.dart';
import '../../../../core/analytics/analytics.dart';

/// [AttachmentsRepository] backed by Drift via `AttachmentsDao`: pictures
/// live as files under [AttachmentFiles.dir], rows track their upload
/// state (`storagePath`, set once `AttachmentUploader` finishes) and
/// their on-device cache state (`localPath`). This repository only picks,
/// copies and inserts the pending row — uploading itself is
/// `AttachmentUploader`'s job (see `data/attachment_uploader.dart`).
@LazySingleton(as: AttachmentsRepository)
class DriftAttachmentsRepository implements AttachmentsRepository {
  DriftAttachmentsRepository(
    this._db,
    this._files,
    this._picker,
    this._storage,
    this._current,
    this._clock,
  );

  final AppDatabase _db;
  final AttachmentFiles _files;
  final PhotoPicker _picker;
  final AttachmentStorage _storage;
  final CurrentPartnership _current;
  final Clock _clock;

  @override
  Stream<List<Attachment>> watchForItem(String itemId) {
    return _db.attachmentsDao
        .watchForParent(AttachmentParent.listItem, itemId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Stream<List<Attachment>> watchForTransaction(String transactionId) {
    return _db.attachmentsDao
        .watchForParent(AttachmentParent.transaction, transactionId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Future<void> reparentTransactionAttachments(
    String fromTransactionId,
    String toTransactionId,
  ) => _db.attachmentsDao.reparent(
    AttachmentParent.transaction,
    fromTransactionId,
    toTransactionId,
    _clock.now(),
  );

  @override
  Future<void> removeAllForTransaction(String transactionId) =>
      _db.attachmentsDao.softDeleteForParent(
        AttachmentParent.transaction,
        transactionId,
        _clock.now(),
      );

  @override
  Future<Attachment?> addFromPicker(
    String itemId, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  }) async {
    final XFile? picked = await _picker.pick(
      fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    if (picked == null) return null;
    return addFromFile(
      itemId,
      picked,
      fromCamera: fromCamera,
      parentType: parentType,
    );
  }

  @override
  Future<Attachment> addFromFile(
    String itemId,
    XFile picked, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  }) async {
    final String id = newId();
    final File file = await _files.importPicked(id, picked);
    final image = await decodeImageFromList(await file.readAsBytes());
    final DateTime now = _clock.now();
    final int position = await _db.attachmentsDao.nextPosition(
      parentType,
      itemId,
    );

    await _db.attachmentsDao.insertLocal(
      AttachmentsCompanion.insert(
        id: id,
        partnershipId: _current.requirePartnershipId(),
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        parentType: parentType,
        parentId: itemId,
        localPath: Value(file.path),
        width: image.width,
        height: image.height,
        position: position,
      ),
    );
    Analytics.track(
      AnalyticsEvent.photoAttached,
      props: <String, Object?>{
        'target': parentType.name,
        'source': fromCamera ? 'camera' : 'library',
      },
    );

    return Attachment(
      id: id,
      parentType: parentType,
      parentId: itemId,
      localPath: file.path,
      width: image.width,
      height: image.height,
      position: position,
    );
  }

  @override
  Future<void> remove(String id) =>
      _db.attachmentsDao.softDelete(id, _clock.now());

  @override
  Future<File?> fileFor(Attachment attachment) async {
    final String? localPath = attachment.localPath;
    if (localPath != null) return File(localPath);

    final String? storagePath = attachment.storagePath;
    if (storagePath == null) return null;

    final bytes = await _storage.download(storagePath);
    final File file = await _files.writeBytes(attachment.id, bytes);
    await _db.attachmentsDao.setLocalPath(attachment.id, file.path);
    return file;
  }
}
