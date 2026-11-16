import 'dart:io';

import 'package:flutter/material.dart' show ThemeMode;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Persists the user's System / Light / Dark choice on this device.
///
/// A device preference, not account data: it is not synced and survives
/// sign-out (`AppDatabase.clearAll` does not touch it).
abstract interface class ThemeModeStore {
  /// The saved choice, or [ThemeMode.system] if none was saved or it
  /// cannot be read.
  Future<ThemeMode> read();

  /// Saves [mode].
  Future<void> write(ThemeMode mode);
}

/// [ThemeModeStore] backed by a one-word file in the app support
/// directory. `test` uses `FakeThemeModeStore` instead, because
/// `path_provider` needs a platform channel.
@LazySingleton(as: ThemeModeStore, env: [Environment.prod])
class FileThemeModeStore implements ThemeModeStore {
  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/theme_mode');
  }

  @override
  Future<ThemeMode> read() async {
    try {
      final File file = await _file();
      if (!await file.exists()) return ThemeMode.system;
      final String name = (await file.readAsString()).trim();
      return ThemeMode.values.firstWhere(
        (ThemeMode m) => m.name == name,
        orElse: () => ThemeMode.system,
      );
    } on Exception {
      return ThemeMode.system;
    }
  }

  @override
  Future<void> write(ThemeMode mode) async {
    final File file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(mode.name, flush: true);
  }
}
