import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// When this device first opened the app and when it last asked for a
/// store rating. Like `HintStore` and `CheckinPrefsStore`, a device
/// preference: not synced, and it survives sign-out.
abstract interface class ReviewPromptStore {
  /// The first launch this store recorded, or `null` before
  /// [recordFirstOpen] has run.
  Future<DateTime?> firstOpenedAt();

  /// Records [at] as the first launch, unless one is already stored.
  Future<void> recordFirstOpen(DateTime at);

  /// When the app last asked the system for a rating, or `null` if never.
  Future<DateTime?> lastAskedAt();

  Future<void> setLastAskedAt(DateTime at);
}

/// In-memory [ReviewPromptStore] for tests and fallbacks.
class MemoryReviewPromptStore implements ReviewPromptStore {
  MemoryReviewPromptStore({this.firstOpen, this.lastAsked});

  DateTime? firstOpen;
  DateTime? lastAsked;

  @override
  Future<DateTime?> firstOpenedAt() async => firstOpen;

  @override
  Future<void> recordFirstOpen(DateTime at) async => firstOpen ??= at;

  @override
  Future<DateTime?> lastAskedAt() async => lastAsked;

  @override
  Future<void> setLastAskedAt(DateTime at) async => lastAsked = at;
}

/// [ReviewPromptStore] backed by a small `key=value` file in the app support
/// directory. `test` uses `FakeReviewPromptStore` instead, because
/// `path_provider` needs a platform channel.
@LazySingleton(as: ReviewPromptStore, env: [Environment.prod])
class FileReviewPromptStore implements ReviewPromptStore {
  static const String _firstOpenKey = 'first_open';
  static const String _lastAskedKey = 'last_asked';

  Map<String, String>? _values;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/review_prompt');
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

  Future<DateTime?> _read(String key) async {
    final String? raw = (await _load())[key];
    return raw == null ? null : DateTime.tryParse(raw);
  }

  @override
  Future<DateTime?> firstOpenedAt() => _read(_firstOpenKey);

  @override
  Future<void> recordFirstOpen(DateTime at) async {
    final Map<String, String> values = await _load();
    if (values.containsKey(_firstOpenKey)) return;
    values[_firstOpenKey] = at.toUtc().toIso8601String();
    await _save();
  }

  @override
  Future<DateTime?> lastAskedAt() => _read(_lastAskedKey);

  @override
  Future<void> setLastAskedAt(DateTime at) async {
    (await _load())[_lastAskedKey] = at.toUtc().toIso8601String();
    await _save();
  }
}
