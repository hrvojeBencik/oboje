import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

/// Device preference for local category budget alerts (80% / 100%).
/// Default is on; not synced and survives sign-out, mirroring
/// `CheckinPrefsStore`.
abstract interface class BudgetAlertPrefsStore {
  /// Whether category budget alerts are enabled on this device (`true` by
  /// default).
  Future<bool> enabled();

  Future<void> setEnabled(bool enabled);
}

/// In-memory [BudgetAlertPrefsStore] for tests and fallbacks.
class MemoryBudgetAlertPrefsStore implements BudgetAlertPrefsStore {
  MemoryBudgetAlertPrefsStore({this.isEnabled = true});

  bool isEnabled;

  @override
  Future<bool> enabled() async => isEnabled;

  @override
  Future<void> setEnabled(bool value) async => isEnabled = value;
}

/// [BudgetAlertPrefsStore] backed by a small file in the app support
/// directory. `test` uses `FakeBudgetAlertPrefsStore` instead.
@LazySingleton(as: BudgetAlertPrefsStore, env: [Environment.prod])
class FileBudgetAlertPrefsStore implements BudgetAlertPrefsStore {
  bool? _cached;

  Future<File> _file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}/budget_alerts');
  }

  @override
  Future<bool> enabled() async {
    final bool? cached = _cached;
    if (cached != null) return cached;
    bool value = true;
    try {
      final File file = await _file();
      if (await file.exists()) {
        value = (await file.readAsString()).trim() != 'off';
      }
    } on Exception {
      // Unreadable: treat as default on.
    }
    return _cached ??= value;
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    _cached = enabled;
    try {
      final File file = await _file();
      await file.parent.create(recursive: true);
      await file.writeAsString(enabled ? 'on' : 'off', flush: true);
    } on Exception {
      // Keeping the in-memory value beats failing here.
    }
  }
}
