import 'package:flutter/material.dart' show ThemeMode;
import 'package:injectable/injectable.dart';

import '../theme/theme_mode_store.dart';

/// In-memory [ThemeModeStore] for [Environment.test]; `prod` uses
/// `FileThemeModeStore`, whose `path_provider` call has no handler under
/// plain `flutter_test`.
@LazySingleton(as: ThemeModeStore, env: [Environment.test])
class FakeThemeModeStore implements ThemeModeStore {
  ThemeMode saved = ThemeMode.system;

  @override
  Future<ThemeMode> read() async => saved;

  @override
  Future<void> write(ThemeMode mode) async => saved = mode;
}
