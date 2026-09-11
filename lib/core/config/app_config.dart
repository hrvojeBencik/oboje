/// Reads Supabase credentials and OAuth config from `--dart-define-from-file`.
/// Values are absent (empty strings) unless the app is run with
/// `--dart-define-from-file=env/dev.json`.
abstract class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const oauthRedirect = 'twogether://login-callback/';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
