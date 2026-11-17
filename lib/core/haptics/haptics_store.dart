import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Persists the Haptics on/off switch on this device (default on). Like
/// `ThemeModeStore`, a device preference that is not synced.
abstract interface class HapticsStore {
  /// The saved choice, `true` if none was saved or it cannot be read.
  Future<bool> read();

  Future<void> write({required bool enabled});
}

/// [HapticsStore] backed by a one-word file in the app support directory.
@LazySingleton(as: HapticsStore, env: [Environment.prod])
class FileHapticsStore implements HapticsStore {
  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/haptics');
  }

  @override
  Future<bool> read() async {
    try {
      final File file = await _file();
      if (!await file.exists()) return true;
      return (await file.readAsString()).trim() != 'off';
    } on Exception {
      return true;
    }
  }

  @override
  Future<void> write({required bool enabled}) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(enabled ? 'on' : 'off', flush: true);
  }
}
