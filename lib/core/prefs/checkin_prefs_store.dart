import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// The weekly check-in's device preferences: whether its Sunday notification
/// is on (default on) and the last week that was finished or swiped away.
/// Like `HintStore` and `LastSeenVersionStore`, a device preference: not
/// synced, and it survives sign-out.
abstract interface class CheckinPrefsStore {
  /// Whether the Sunday 19:00 reminder is on. `true` until switched off.
  Future<bool> notificationEnabled();

  Future<void> setNotificationEnabled(bool enabled);

  /// The key (`CheckinWeek.key`) of the last week finished or dismissed, or
  /// `null` if there is none.
  Future<String?> doneWeekKey();

  Future<void> markWeekDone(String weekKey);
}

/// In-memory [CheckinPrefsStore] for tests and fallbacks.
class MemoryCheckinPrefsStore implements CheckinPrefsStore {
  MemoryCheckinPrefsStore({this.enabled = true, this.doneWeek});

  bool enabled;
  String? doneWeek;

  @override
  Future<bool> notificationEnabled() async => enabled;

  @override
  Future<void> setNotificationEnabled(bool value) async => enabled = value;

  @override
  Future<String?> doneWeekKey() async => doneWeek;

  @override
  Future<void> markWeekDone(String weekKey) async => doneWeek = weekKey;
}

/// [CheckinPrefsStore] backed by a two-line `key=value` file in the app
/// support directory. `test` uses `FakeCheckinPrefsStore` instead, because
/// `path_provider` needs a platform channel.
@LazySingleton(as: CheckinPrefsStore, env: [Environment.prod])
class FileCheckinPrefsStore implements CheckinPrefsStore {
  Map<String, String>? _values;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/weekly_checkin');
  }

  Future<Map<String, String>> _load() async {
    final Map<String, String>? cached = _values;
    if (cached != null) return cached;
    final Map<String, String> loaded = <String, String>{};
    try {
      final File file = await _file();
      if (await file.exists()) {
        for (final String line in await file.readAsLines()) {
          final int at = line.indexOf('=');
          if (at > 0) {
            loaded[line.substring(0, at).trim()] = line
                .substring(at + 1)
                .trim();
          }
        }
      }
    } on Exception {
      // Unreadable: treat as defaults.
    }
    return _values ??= loaded;
  }

  Future<void> _save(Map<String, String> values) async {
    try {
      final File file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(
        values.entries.map((e) => '${e.key}=${e.value}').join('\n'),
        flush: true,
      );
    } on Exception {
      // Showing the card again beats failing here.
    }
  }

  @override
  Future<bool> notificationEnabled() async =>
      (await _load())['notify'] != 'off';

  @override
  Future<void> setNotificationEnabled(bool enabled) async {
    final Map<String, String> values = await _load();
    values['notify'] = enabled ? 'on' : 'off';
    await _save(values);
  }

  @override
  Future<String?> doneWeekKey() async {
    final String? value = (await _load())['done'];
    return value == null || value.isEmpty ? null : value;
  }

  @override
  Future<void> markWeekDone(String weekKey) async {
    final Map<String, String> values = await _load();
    values['done'] = weekKey;
    await _save(values);
  }
}
