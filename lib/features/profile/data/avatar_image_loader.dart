import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import 'avatar_storage.dart';

/// Where [AvatarImageLoader] keeps its files. A named typedef because
/// `injectable` cannot resolve an inline function type.
typedef AvatarCacheDirectory = Future<Directory> Function();

Future<Directory> _systemCacheDirectory() => getTemporaryDirectory();

/// Fetches avatar bytes for a Storage path, from a file cache when it can.
///
/// The bucket is private, so a photo is downloaded with the user's session
/// instead of through a signed URL: nothing expires, and since a new photo
/// is always a new object name, a cached file is never stale. Disk problems
/// only cost a re-download.
@lazySingleton
class AvatarImageLoader {
  AvatarImageLoader(
    this._storage, {
    @ignoreParam this._cacheDirectory = _systemCacheDirectory,
  });

  final AvatarStorage _storage;
  final AvatarCacheDirectory _cacheDirectory;

  Future<Uint8List> load(String path) async {
    final File? file = await _fileFor(path);
    if (file != null) {
      try {
        if (await file.exists()) return await file.readAsBytes();
      } catch (_) {}
    }
    final Uint8List bytes = await _storage.download(path);
    if (file != null) {
      try {
        await file.writeAsBytes(bytes, flush: true);
      } catch (_) {}
    }
    return bytes;
  }

  /// Deletes every cached photo except those in [paths], so a changed or
  /// former partner's photo does not linger on the phone.
  Future<void> retainOnly(Set<String> paths) async {
    try {
      final Directory dir = await _directory();
      final Set<String> keep = paths.map(_fileName).toSet();
      await for (final FileSystemEntity entity in dir.list()) {
        final String name = entity.uri.pathSegments.last;
        if (entity is File && !keep.contains(name)) await entity.delete();
      }
    } catch (_) {}
  }

  Future<Directory> _directory() async {
    final Directory root = await _cacheDirectory();
    return Directory('${root.path}/avatars').create(recursive: true);
  }

  Future<File?> _fileFor(String path) async {
    try {
      return File('${(await _directory()).path}/${_fileName(path)}');
    } catch (_) {
      return null;
    }
  }

  static String _fileName(String path) => path.replaceAll('/', '_');
}
