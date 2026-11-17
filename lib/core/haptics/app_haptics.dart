import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show DismissUpdateDetails;

/// The app's one haptic vocabulary. Call a semantic method from the
/// interaction that caused it, exactly once per user action; never from
/// scrolling, passive updates (partner changes, sync status) or app start.
///
/// Mapping (see `design-system/motion.md`, "Haptics"):
///
/// | method       | iOS                          | Android                 |
/// |--------------|------------------------------|-------------------------|
/// | [selection]  | selectionClick               | selectionClick          |
/// | [tap]        | lightImpact                  | lightImpact             |
/// | [toggleOn]   | mediumImpact                 | mediumImpact            |
/// | [success]    | successNotification          | mediumImpact            |
/// | [warning]    | warningNotification          | mediumImpact            |
/// | [error]      | errorNotification            | heavyImpact             |
///
/// Notification haptics only exist on iOS and on Android 11+ (and do
/// nothing below that), so Android uses the impacts, which work everywhere.
///
/// Static so const widgets can use it without plumbing. Tests observe it
/// through the `SystemChannels.platform` mock (`HapticFeedback.vibrate`
/// calls), or switch it off with [enabled].
abstract final class AppHaptics {
  /// The user's Settings switch (on by default). `HapticsCubit` keeps it
  /// in sync with the saved preference.
  static bool enabled = true;

  /// Tab change, segmented control, chip, picker, week-strip day, toggle.
  static void selection() => _fire(HapticFeedback.selectionClick);

  /// Primary button press, FAB open, opening a sheet from an action.
  static void tap() => _fire(HapticFeedback.lightImpact);

  /// Checking off an item, marking something done.
  static void toggleOn() => _fire(HapticFeedback.mediumImpact);

  /// Something was saved or completed (expense, event, list, settle up,
  /// pairing connected).
  static void success() => _fire(
    _isIos ? HapticFeedback.successNotification : HapticFeedback.mediumImpact,
  );

  /// A destructive confirmation appeared, or a swipe crossed its delete
  /// threshold.
  static void warning() => _fire(
    _isIos ? HapticFeedback.warningNotification : HapticFeedback.mediumImpact,
  );

  /// Validation failed or a save failed.
  static void error() => _fire(
    _isIos ? HapticFeedback.errorNotification : HapticFeedback.heavyImpact,
  );

  /// `Dismissible.onUpdate` handler: one [warning] when a swipe-to-delete
  /// crosses its threshold (not again while dragging back and forth is
  /// still past it, and not on the way back).
  static void swipeThreshold(DismissUpdateDetails details) {
    if (details.reached && !details.previousReached) warning();
  }

  static bool get _isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static void _fire(Future<void> Function() haptic) {
    if (!enabled) return;
    haptic();
  }
}
