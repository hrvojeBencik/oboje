import 'dart:io';
import 'dart:typed_data';

/// Abstraction over the Storage bucket `AttachmentsRepository` and
/// `AttachmentUploader` upload photos to and download them from.
/// `SupabaseAttachmentStorage` (`core/sync/supabase_attachment_storage.dart`)
/// talks to the real `attachments` Supabase Storage bucket for
/// [Environment.prod]; `FakeAttachmentStorage`
/// (`core/testing/fake_attachment_storage.dart`) keeps files in memory for
/// [Environment.test]. Mirrors the `RemoteStore` split in
/// `core/sync/remote_store.dart`.
abstract class AttachmentStorage {
  /// Uploads [file]'s bytes to [path] in the bucket, overwriting anything
  /// already there.
  Future<void> upload(String path, File file);

  /// Downloads the bytes stored at [path].
  Future<Uint8List> download(String path);
}
