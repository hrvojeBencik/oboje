import 'dart:typed_data';

/// The private `avatars` Storage bucket. Objects are named
/// `<userId>/<random>.jpg`; that path is what `profiles.avatar_url` holds.
/// `SupabaseAvatarStorage` talks to the real bucket for
/// [Environment.prod]; `FakeAvatarStorage`
/// (`core/testing/fake_avatar_storage.dart`) keeps bytes in memory for
/// [Environment.test].
abstract class AvatarStorage {
  /// Stores [jpeg] as a new object in [userId]'s folder and returns its
  /// path. Never overwrites: every call makes a new object.
  Future<String> upload(String userId, Uint8List jpeg);

  /// The bytes stored at [path].
  Future<Uint8List> download(String path);

  /// Deletes the object at [path]; a missing object is not an error.
  Future<void> delete(String path);

  /// Deletes every object in [userId]'s folder (account deletion).
  Future<void> deleteAll(String userId);
}
