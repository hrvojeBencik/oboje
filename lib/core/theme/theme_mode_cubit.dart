import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'theme_mode_store.dart';
import '../analytics/analytics.dart';

/// The app's System / Light / Dark setting. Starts at [ThemeMode.system],
/// so the app follows the device until the user picks otherwise.
///
/// One instance for the app: the root `MaterialApp` listens to it and
/// the settings screen changes it.
@lazySingleton
class ThemeModeCubit extends Cubit<ThemeMode> {
  ThemeModeCubit(this._store) : super(ThemeMode.system);

  final ThemeModeStore _store;

  /// Restores the saved choice. Called once before the first frame.
  Future<void> load() async => emit(await _store.read());

  /// Applies [mode] immediately and saves it. A failed save keeps the
  /// choice for this run.
  Future<void> select(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    Analytics.track(
      AnalyticsEvent.themeChanged,
      props: <String, Object?>{'mode': mode.name},
    );
    try {
      await _store.write(mode);
    } catch (error) {
      debugPrint('ThemeModeCubit: saving $mode failed: $error');
    }
  }
}
