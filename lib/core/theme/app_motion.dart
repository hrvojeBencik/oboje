import 'package:flutter/widgets.dart';

/// Motion tokens from `design-system/tokens.json` and
/// `design-system/motion.md`: three durations and three curves.
///
/// Nothing lasts longer than [durationSlow] except a sheet following the
/// finger. When the platform asks for reduced motion, use [resolve] (or
/// `context.motion(...)`) so the movement is skipped.
abstract final class AppMotion {
  /// 120ms: presses, chip and toggle changes.
  static const Duration durationFast = Duration(milliseconds: 120);

  /// 240ms: check-off, card changes, tab change.
  static const Duration durationBase = Duration(milliseconds: 240);

  /// 380ms: screen and shared-element transitions, digit roll.
  static const Duration durationSlow = Duration(milliseconds: 380);

  /// `cubic-bezier(0.2, 0, 0, 1)`: default for anything that moves.
  static const Cubic easeStandard = Cubic(0.2, 0, 0, 1);

  /// `cubic-bezier(0.4, 0, 1, 1)`: elements leaving the screen.
  static const Cubic easeExit = Cubic(0.4, 0, 1, 1);

  /// `cubic-bezier(0.34, 1.4, 0.64, 1)`: the CSS stand-in for the spring.
  /// Use it only where a [Curve] is required; prefer [spring].
  static const Cubic easeSpring = Cubic(0.34, 1.4, 0.64, 1);

  /// Not a token: the spring for sheets, numpad keys and the plus button
  /// ("spring, light bounce" in `motion.md`). A damping ratio of 0.8 gives
  /// a small overshoot that settles in about [durationSlow].
  static final SpringDescription spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 380,
    ratio: 0.8,
  );

  /// Durations by token name, for tests and tooling.
  static const Map<String, Duration> durationsByTokenName = <String, Duration>{
    'duration-fast': durationFast,
    'duration-base': durationBase,
    'duration-slow': durationSlow,
  };

  /// Curves by token name, for tests and tooling.
  static const Map<String, Cubic> easingsByTokenName = <String, Cubic>{
    'ease-standard': easeStandard,
    'ease-exit': easeExit,
    'ease-spring': easeSpring,
  };

  /// Whether the platform asks for reduced motion (iOS Reduce Motion,
  /// Android "Remove animations"). False when there is no [MediaQuery].
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or [Duration.zero] when the platform asks for reduced
  /// motion.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduceMotion(context) ? Duration.zero : duration;
}

/// `context.motion(AppMotion.durationBase)`: shorthand for
/// [AppMotion.resolve].
extension AppMotionContext on BuildContext {
  /// [duration], or [Duration.zero] when the platform asks for reduced
  /// motion.
  Duration motion(Duration duration) => AppMotion.resolve(this, duration);
}
