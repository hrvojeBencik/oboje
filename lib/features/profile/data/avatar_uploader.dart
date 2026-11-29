import 'dart:typed_data';

import 'package:injectable/injectable.dart';

import 'avatar_storage.dart';

/// Orders the two halves of changing a profile photo, the Storage object
/// and the `profiles.avatar_url` write, so a failure in between never
/// leaves the profile pointing at nothing or an orphan behind.
@lazySingleton
class AvatarUploader {
  AvatarUploader(this._storage);

  final AvatarStorage _storage;

  /// Uploads [jpeg], hands the new path to [commit] (which writes it to the
  /// profile), then deletes [oldPath]. If [commit] throws, the new object is
  /// removed again and the error propagates, so the old photo stays. Failing
  /// to delete the old object is ignored: it is unreachable (nothing points
  /// at it) and the next account deletion sweeps the whole folder.
  Future<T> replace<T>({
    required String userId,
    required Uint8List jpeg,
    required String? oldPath,
    required Future<T> Function(String newPath) commit,
  }) async {
    final String newPath = await _storage.upload(userId, jpeg);
    final T result;
    try {
      result = await commit(newPath);
    } catch (_) {
      await _deleteQuietly(newPath);
      rethrow;
    }
    if (oldPath != null) await _deleteQuietly(oldPath);
    return result;
  }

  /// Runs [commit] (which clears the profile's photo), then deletes
  /// [oldPath].
  Future<T> remove<T>({
    required String? oldPath,
    required Future<T> Function() commit,
  }) async {
    final T result = await commit();
    if (oldPath != null) await _deleteQuietly(oldPath);
    return result;
  }

  Future<void> _deleteQuietly(String path) async {
    try {
      await _storage.delete(path);
    } catch (_) {}
  }
}
