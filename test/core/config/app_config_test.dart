import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('isConfigured is false when defines are absent', () {
      expect(AppConfig.supabaseUrl, isEmpty);
      expect(AppConfig.supabaseAnonKey, isEmpty);
      expect(AppConfig.isConfigured, isFalse);
    });

    test('oauthRedirect equals the constant', () {
      expect(AppConfig.oauthRedirect, 'twogether://login-callback/');
    });
  });
}
