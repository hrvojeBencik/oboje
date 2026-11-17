import 'dart:ui' show PlatformDispatcher;

/// Compile-time switches for the store demo mode; see `README.md` in this
/// folder. Every value is a `const`, so without
/// `--dart-define=STORE_DEMO=true` the compiler drops all demo code from
/// the build.
abstract class StoreDemo {
  /// Whether the app starts in the offline, pre-seeded demo mode.
  static const bool enabled = bool.fromEnvironment('STORE_DEMO');

  /// The screen to open straight away (see `StoreDemoScreen`); empty for
  /// the normal Home tab.
  static const String screen = String.fromEnvironment('STORE_DEMO_SCREEN');

  /// Language override (`en` or `hr`) honoured only in demo mode; empty
  /// follows the device.
  static const String forceLocale = String.fromEnvironment('FORCE_LOCALE');

  /// The language the seeded content is written in: the forced one, else
  /// the device's, `hr` or `en`.
  static String contentLanguage() {
    final String code = forceLocale.isNotEmpty
        ? forceLocale
        : PlatformDispatcher.instance.locale.languageCode;
    return code == 'hr' ? 'hr' : 'en';
  }
}
