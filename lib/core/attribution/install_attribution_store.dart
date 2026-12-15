import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import 'install_source.dart';

/// The install source this device settled on, and how many times reading
/// the referrer failed. Like `ReviewPromptStore`, a device preference: not
/// synced, it survives sign-out and goes away with the app.
abstract interface class InstallAttributionStore {
  /// The stored source, or null before attribution has finished.
  Future<InstallSource?> source();

  Future<void> setSource(InstallSource source);

  /// Failed attempts to read the referrer so far.
  Future<int> failedAttempts();

  Future<void> setFailedAttempts(int count);
}

/// In-memory [InstallAttributionStore] for tests and fallbacks.
class MemoryInstallAttributionStore implements InstallAttributionStore {
  MemoryInstallAttributionStore({this.stored, this.failures = 0});

  InstallSource? stored;
  int failures;

  @override
  Future<InstallSource?> source() async => stored;

  @override
  Future<void> setSource(InstallSource source) async => stored = source;

  @override
  Future<int> failedAttempts() async => failures;

  @override
  Future<void> setFailedAttempts(int count) async => failures = count;
}

/// [InstallAttributionStore] backed by a small `key=value` file in the app
/// support directory. `test` uses `FakeInstallAttributionStore` instead.
@LazySingleton(as: InstallAttributionStore, env: [Environment.prod])
class FileInstallAttributionStore implements InstallAttributionStore {
  static const String _sourceKey = 'source';
  static const String _failuresKey = 'failures';

  Map<String, String>? _values;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/install_attribution');
  }

  Future<Map<String, String>> _load() async {
    final Map<String, String>? cached = _values;
    if (cached != null) return cached;
    final Map<String, String> values = <String, String>{};
    try {
      final File file = await _file();
      if (await file.exists()) {
        for (final String line in await file.readAsLines()) {
          final int eq = line.indexOf('=');
          if (eq > 0) values[line.substring(0, eq)] = line.substring(eq + 1);
        }
      }
    } on Exception {
      // Unreadable: treat as empty.
    }
    return _values ??= values;
  }

  Future<void> _save() async {
    final Map<String, String> values = await _load();
    try {
      final File file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        values.entries.map((e) => '${e.key}=${e.value}').join('\n'),
        flush: true,
      );
    } on Exception {
      // Keeping the in-memory values beats failing here.
    }
  }

  @override
  Future<InstallSource?> source() async =>
      InstallSource.fromSignal((await _load())[_sourceKey]);

  @override
  Future<void> setSource(InstallSource source) async {
    (await _load())[_sourceKey] = source.signal;
    await _save();
  }

  @override
  Future<int> failedAttempts() async =>
      int.tryParse((await _load())[_failuresKey] ?? '') ?? 0;

  @override
  Future<void> setFailedAttempts(int count) async {
    (await _load())[_failuresKey] = '$count';
    await _save();
  }
}
