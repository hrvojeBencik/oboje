import 'dart:io';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// A function that resolves the attachments cache directory. A named
/// typedef (rather than an inline function type) because `injectable`'s
/// code generator cannot resolve an anonymous function-typed constructor
/// parameter.
typedef AttachmentDirProvider = Future<Directory> Function();

/// Owns the `<documents>/attachments` directory photos are cached in:
/// picked photos are copied there immediately ([importPicked]); photos
/// synced from the partner are downloaded and written there on first view
/// ([writeBytes]). [dirProvider] lets tests substitute a temp directory
/// instead of the real app documents dir, which `path_provider` cannot
/// resolve without a platform channel under plain `flutter_test`.
@lazySingleton
class AttachmentFiles {
  AttachmentFiles({@ignoreParam AttachmentDirProvider? dirProvider})
    : _dirProvider = dirProvider ?? _defaultDir;

  final AttachmentDirProvider _dirProvider;

  static Future<Directory> _defaultDir() async {
    final Directory docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/attachments');
  }

  /// The attachments cache directory, created if it doesn't exist yet.
  Future<Directory> dir() async {
    final Directory directory = await _dirProvider();
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  /// The on-device path an attachment with [id] is (or will be) stored at.
  Future<File> pathFor(String id) async {
    final Directory directory = await dir();
    return File('${directory.path}/$id.jpg');
  }

  /// Copies [picked] into [pathFor]`(id)` and returns the resulting file.
  Future<File> importPicked(String id, XFile picked) async {
    final File destination = await pathFor(id);
    await destination.writeAsBytes(await picked.readAsBytes());
    return destination;
  }

  /// Writes [bytes] (downloaded from remote storage) into [pathFor]`(id)`
  /// and returns the resulting file.
  Future<File> writeBytes(String id, Uint8List bytes) async {
    final File destination = await pathFor(id);
    await destination.writeAsBytes(bytes);
    return destination;
  }
}
