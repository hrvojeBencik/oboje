import 'dart:io';

import '../entities/attachment.dart';

/// Contract for reading and writing photo attachments on a list item,
/// scoped to the caller's active partnership (`CurrentPartnership`).
/// Implemented by
/// [DriftAttachmentsRepository](../../data/repositories/drift_attachments_repository.dart);
/// tests may provide a fake.
abstract class AttachmentsRepository {
  /// Attachments for [itemId], live, ordered by position, excluding
  /// soft-deleted.
  Stream<List<Attachment>> watchForItem(String itemId);

  /// Opens the picker (camera or photo library), copies the chosen photo
  /// into the app's documents dir and inserts a local-only row for it
  /// (`AttachmentUploader` uploads it later). Returns `null` if the user
  /// cancelled the picker.
  Future<Attachment?> addFromPicker(String itemId, {required bool fromCamera});

  /// Soft-deletes the attachment with [id].
  Future<void> remove(String id);

  /// The on-device file for [attachment]: the cached local file if there
  /// is one already; otherwise downloads it from remote storage, caches
  /// it and returns the result. Returns `null` if [attachment] has
  /// neither a local file nor a remote one yet.
  Future<File?> fileFor(Attachment attachment);
}
