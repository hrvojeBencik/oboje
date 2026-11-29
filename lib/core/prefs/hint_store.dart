import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Remembers, per device, which one-time hints have already been shown
/// (for example the swipe-to-delete peek on a surface). Like
/// `ThemeModeStore`, a device preference: not synced, and it survives
/// sign-out.
abstract interface class HintStore {
  /// Marks [key] as shown and returns `true` only the first time it is
  /// asked for. Concurrent callers for the same key get `true` once.
  Future<bool> claim(String key);

  /// Whether [key] was claimed before, without claiming it.
  Future<bool> isClaimed(String key);
}

/// In-memory [HintStore]; also the fallback for widgets built without the
/// dependency graph (plain widget tests).
class MemoryHintStore implements HintStore {
  final Set<String> seen = <String>{};

  @override
  Future<bool> claim(String key) async => seen.add(key);

  @override
  Future<bool> isClaimed(String key) async => seen.contains(key);
}

/// [HintStore] backed by a newline-separated file in the app support
/// directory. `test` uses `FakeHintStore` instead, because `path_provider`
/// needs a platform channel.
@LazySingleton(as: HintStore, env: [Environment.prod])
class FileHintStore implements HintStore {
  Set<String>? _seen;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/seen_hints');
  }

  Future<Set<String>> _load() async {
    final Set<String>? cached = _seen;
    if (cached != null) return cached;
    Set<String> loaded = <String>{};
    try {
      final File file = await _file();
      if (await file.exists()) {
        loaded = (await file.readAsLines())
            .map((String l) => l.trim())
            .where((String l) => l.isNotEmpty)
            .toSet();
      }
    } on Exception {
      // Unreadable: treat as nothing seen.
    }
    // A concurrent load may have finished first; keep one shared set.
    return _seen ??= loaded;
  }

  @override
  Future<bool> isClaimed(String key) async => (await _load()).contains(key);

  @override
  Future<bool> claim(String key) async {
    final Set<String> seen = await _load();
    if (!seen.add(key)) return false;
    try {
      final File file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(seen.join('\n'), flush: true);
    } on Exception {
      // Showing the hint again next launch beats failing here.
    }
    return true;
  }
}
