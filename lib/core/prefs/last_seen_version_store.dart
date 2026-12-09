import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Remembers, per device, the last app version for which the user has already
/// seen (or been silently enrolled past) the "What's new" sheet.
///
/// Like `HintStore` and `ThemeModeStore`, this is a device preference: not
/// synced, and it survives sign-out (`AppDatabase.clearAll` does not touch it).
abstract interface class LastSeenVersionStore {
  /// The last recorded version string (e.g. `'1.1.0'`), or `null` if no
  /// version has ever been stored on this device.
  Future<String?> read();

  /// Persists [version] as the last seen version.
  Future<void> write(String version);
}

/// In-memory [LastSeenVersionStore] for tests and fallbacks.
class MemoryLastSeenVersionStore implements LastSeenVersionStore {
  MemoryLastSeenVersionStore({this.saved});

  String? saved;

  @override
  Future<String?> read() async => saved;

  @override
  Future<void> write(String version) async => saved = version;
}

/// [LastSeenVersionStore] backed by a one-line file in the app support
/// directory. `test` uses `FakeLastSeenVersionStore` instead, because
/// `path_provider` needs a platform channel.
@LazySingleton(as: LastSeenVersionStore, env: [Environment.prod])
class FileLastSeenVersionStore implements LastSeenVersionStore {
  bool _loaded = false;
  String? _cached;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/last_seen_version');
  }

  @override
  Future<String?> read() async {
    if (_loaded) return _cached;
    String? loaded;
    try {
      final File file = await _file();
      if (await file.exists()) {
        final String raw = (await file.readAsString()).trim();
        loaded = raw.isEmpty ? null : raw;
      }
    } on Exception {
      // Unreadable: treat as never stored.
    }
    _loaded = true;
    return _cached ??= loaded;
  }

  @override
  Future<void> write(String version) async {
    final String trimmed = version.trim();
    _loaded = true;
    _cached = trimmed;
    try {
      final File file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(trimmed, flush: true);
    } on Exception {
      // Showing the notes again next launch beats failing here.
    }
  }
}
