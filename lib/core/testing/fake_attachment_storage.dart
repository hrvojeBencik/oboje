import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import '../sync/attachment_storage.dart';

/// In-memory [AttachmentStorage] for [Environment.test]: keeps uploaded
/// bytes in a map instead of talking to Supabase Storage. `prod` uses
/// `SupabaseAttachmentStorage` instead (see
/// `core/sync/supabase_attachment_storage.dart`).
@LazySingleton(as: AttachmentStorage, env: [Environment.test])
class FakeAttachmentStorage implements AttachmentStorage {
  final Map<String, Uint8List> _files = {};

  /// One entry per [upload] call, in call order, e.g. `'p1/item1/a1.jpg'`.
  /// Never cleared automatically.
  final List<String> uploads = [];

  /// One entry per [download] call, in call order. Never cleared
  /// automatically.
  final List<String> downloads = [];

  bool _failNext = false;

  /// The next [upload] call throws instead of storing the file. Consumed
  /// once.
  void failNextUpload() => _failNext = true;

  @override
  Future<void> upload(String path, File file) async {
    uploads.add(path);
    if (_failNext) {
      _failNext = false;
      throw StateError('upload failed (forced by failNextUpload)');
    }
    _files[path] = await file.readAsBytes();
  }

  @override
  Future<Uint8List> download(String path) async {
    downloads.add(path);
    final bytes = _files[path];
    if (bytes == null) {
      throw StateError('FakeAttachmentStorage: no file at $path');
    }
    return bytes;
  }
}
