import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'avatar_storage.dart';

/// [AvatarStorage] backed by the private `avatars` bucket (see
/// `supabase/migrations/20261129000200_avatars.sql`).
@LazySingleton(as: AvatarStorage, env: [Environment.prod])
class SupabaseAvatarStorage implements AvatarStorage {
  SupabaseAvatarStorage(this._client);

  final SupabaseClient _client;

  static const String _bucket = 'avatars';
  static const Uuid _uuid = Uuid();

  StorageFileApi get _files => _client.storage.from(_bucket);

  @override
  Future<String> upload(String userId, Uint8List jpeg) async {
    final String path = '$userId/${_uuid.v4()}.jpg';
    await _files.uploadBinary(
      path,
      jpeg,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    return path;
  }

  @override
  Future<Uint8List> download(String path) => _files.download(path);

  @override
  Future<void> delete(String path) async {
    await _files.remove(<String>[path]);
  }

  @override
  Future<void> deleteAll(String userId) async {
    final List<FileObject> objects = await _files.list(path: userId);
    if (objects.isEmpty) return;
    await _files.remove(<String>[
      for (final FileObject object in objects) '$userId/${object.name}',
    ]);
  }
}
