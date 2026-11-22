/// Reads Supabase credentials and OAuth config from `--dart-define-from-file`.
/// Values are absent (empty strings) unless the app is run with
/// `--dart-define-from-file=env/dev.json`.
abstract class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const oauthRedirect = 'oboje://login-callback/';

  /// Shown as the literal version caption on the Settings screen;
  /// `package_info_plus` is not added in M1 (YAGNI).
  static const appVersion = '1.1.0';

  /// Public legal pages, opened in the in-app browser from the Welcome
  /// screen and Settings.
  static const termsUrl = 'https://oboje.app/terms';
  static const privacyUrl = 'https://oboje.app/privacy';

  /// Google OAuth Web client ID, used as `serverClientId` so Supabase can
  /// verify the ID token. Empty unless U2 has been completed and the value
  /// is passed via `env/dev.json`.
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  /// Google OAuth iOS client ID, used as `clientId` on the iOS platform.
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  /// Sentry DSN for crash/error reporting. Empty unless passed via
  /// `env/dev.json` or `env/prod.json`; when empty, Sentry is never
  /// initialised (see `main.dart`).
  static const sentryDsn = String.fromEnvironment('SENTRY_DSN');

  /// Deployment environment tag reported to Sentry (`environment` field).
  /// Defaults to `dev` so a build run without `APP_ENV` set still tags
  /// events sensibly instead of leaving Sentry's own default.
  static const environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  /// MightyS Pulse app key for product analytics (`Analytics`). Not a
  /// secret: it only identifies the app and ships inside the build. One key
  /// serves debug and release; debug builds send test signals that Pulse
  /// keeps apart from release data. Empty unless passed via `env/*.json`,
  /// and then analytics is never started (tests, CI, store demo).
  static const pulseAppKey = String.fromEnvironment('PULSE_APP_KEY');

  /// Whether `Analytics` should start Pulse.
  static bool get pulseEnabled => pulseAppKey.isNotEmpty;

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isGoogleConfigured =>
      googleWebClientId.isNotEmpty && googleIosClientId.isNotEmpty;

  /// Whether Sentry should be initialised. False by default (no DSN
  /// configured), so dev builds and tests never talk to Sentry.
  static bool get sentryEnabled => sentryDsn.isNotEmpty;
}
