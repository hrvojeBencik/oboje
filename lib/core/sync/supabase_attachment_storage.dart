import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'attachment_storage.dart';

/// [AttachmentStorage] backed by the private `attachments` bucket in
/// Supabase Storage. See `core/sync/attachment_storage.dart`.
@LazySingleton(as: AttachmentStorage, env: [Environment.prod])
class SupabaseAttachmentStorage implements AttachmentStorage {
  SupabaseAttachmentStorage(this._client);

  final SupabaseClient _client;

  static const String _bucket = 'attachments';

  @override
  Future<void> upload(String path, File file) async {
    await _client.storage
        .from(_bucket)
        .upload(path, file, fileOptions: const FileOptions(upsert: true));
  }

  @override
  Future<Uint8List> download(String path) {
    return _client.storage.from(_bucket).download(path);
  }
}
