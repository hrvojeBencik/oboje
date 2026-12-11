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

  /// `--dart-define=STORE_DEMO_PLUS=true`: the demo couple has Oboje Plus,
  /// for screenshots and walkthroughs of the Plus features.
  static const bool plus = bool.fromEnvironment('STORE_DEMO_PLUS');

  /// Language override (any supported language code, e.g. `de`) honoured only in demo mode; empty
  /// follows the device.
  static const String forceLocale = String.fromEnvironment('FORCE_LOCALE');

  /// The language the seeded content is written in: the forced one, else
  /// the device's. `demoStringsFor` falls back to English for a language
  /// without its own demo texts.
  static String contentLanguage() {
    return forceLocale.isNotEmpty
        ? forceLocale
        : PlatformDispatcher.instance.locale.languageCode;
  }
}
