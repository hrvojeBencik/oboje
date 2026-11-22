import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'app_haptics.dart';
import 'haptics_store.dart';
import '../analytics/analytics.dart';

/// The Settings "Haptics" switch. State is whether haptics are on;
/// every change is mirrored into [AppHaptics.enabled].
@lazySingleton
class HapticsCubit extends Cubit<bool> {
  HapticsCubit(this._store) : super(true);

  final HapticsStore _store;

  /// Restores the saved choice. Called once before the first frame.
  Future<void> load() async {
    final bool enabled = await _store.read();
    AppHaptics.enabled = enabled;
    emit(enabled);
    Analytics.track(
      AnalyticsEvent.hapticsToggled,
      props: <String, Object?>{'enabled': enabled},
    );
  }

  /// Applies [enabled] immediately and saves it. A failed save keeps the
  /// choice for this run.
  Future<void> setEnabled(bool enabled) async {
    if (enabled == state) return;
    AppHaptics.enabled = enabled;
    emit(enabled);
    try {
      await _store.write(enabled: enabled);
    } catch (error) {
      debugPrint('HapticsCubit: saving $enabled failed: $error');
    }
  }
}
