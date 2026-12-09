import 'dart:io';

import 'package:image_picker/image_picker.dart' show XFile;

import '../../../../core/db/converters.dart' show AttachmentParent;
import '../entities/attachment.dart';

/// Contract for reading and writing photo attachments on a list item or
/// a transaction (receipt),
/// scoped to the caller's active partnership (`CurrentPartnership`).
/// Implemented by
/// [DriftAttachmentsRepository](../../data/repositories/drift_attachments_repository.dart);
/// tests may provide a fake.
abstract class AttachmentsRepository {
  /// Attachments for [itemId], live, ordered by position, excluding
  /// soft-deleted.
  Stream<List<Attachment>> watchForItem(String itemId);

  /// Attachments (receipts) for the transaction [transactionId], live,
  /// ordered by position, excluding soft-deleted.
  Stream<List<Attachment>> watchForTransaction(String transactionId);

  /// Opens the picker (camera or photo library), copies the chosen photo
  /// into the app's documents dir and inserts a local-only row for it
  /// under [parentType]/[itemId] (`AttachmentUploader` uploads it later).
  /// Returns `null` if the user cancelled the picker. [itemId] is the
  /// parent's id, whatever its kind.
  Future<Attachment?> addFromPicker(
    String itemId, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  });

  /// Attaches an already picked [photo] (e.g. one a receipt scan just read)
  /// to [parentId] exactly like [addFromPicker] would, copying it into the
  /// app's documents dir. [fromCamera] only labels the analytics event.
  Future<Attachment> addFromFile(
    String parentId,
    XFile photo, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  });

  /// Moves the receipts attached to the provisional transaction id
  /// [fromTransactionId] (a sheet that had not saved yet) to the saved
  /// transaction [toTransactionId].
  Future<void> reparentTransactionAttachments(
    String fromTransactionId,
    String toTransactionId,
  );

  /// Soft-deletes every receipt of [transactionId] (e.g. an unsaved
  /// sheet was dismissed).
  Future<void> removeAllForTransaction(String transactionId);

  /// Soft-deletes the attachment with [id].
  Future<void> remove(String id);

  /// The on-device file for [attachment]: the cached local file if there
  /// is one already; otherwise downloads it from remote storage, caches
  /// it and returns the result. Returns `null` if [attachment] has
  /// neither a local file nor a remote one yet.
  Future<File?> fileFor(Attachment attachment);
}
