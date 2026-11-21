import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform;
import 'package:injectable/injectable.dart';

import '../../../core/config/app_config.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../domain/device_token_repository.dart';
import '../domain/notification_prefs_repository.dart';
import '../domain/push_gateway.dart';
import '../domain/push_message.dart';

/// Keeps this device's push token in `device_tokens` and the user's UTC
/// offset in `notification_prefs.tz`. It knows nothing about the session
/// (the callers decide when a user is signed in), which is why
/// `SupabaseAuthRepository` can use it for sign-out without a dependency
/// cycle.
///
/// Every method is best effort: a failed network call is logged and
/// retried the next time the app starts with a ready session.
@lazySingleton
class PushRegistrar {
  PushRegistrar(this._gateway, this._tokens, this._prefs, this._locale);

  final PushGateway _gateway;
  final DeviceTokenRepository _tokens;
  final NotificationPrefsRepository _prefs;
  final LocaleCubit _locale;

  String? _registeredToken;

  /// The OS permission, without prompting.
  Future<PushPermission> permission() => _gateway.permission();

  /// Shows the system prompt and, if the user agrees, registers the token.
  /// Returns whether push is now allowed.
  Future<bool> requestAndRegister() async {
    final PushPermission result = await _gateway.requestPermission();
    if (result != PushPermission.granted) return false;
    await registerIfPermitted();
    return true;
  }

  /// Registers this device when the OS permission is already granted;
  /// never prompts.
  Future<void> registerIfPermitted() async {
    if (await _gateway.permission() != PushPermission.granted) return;
    final String? token = await _gateway.getToken();
    if (token == null) return;
    await registerToken(token);
  }

  /// Upserts [token] (first registration, or the provider rotated it).
  Future<void> registerToken(String token) async {
    try {
      await _tokens.upsert(
        DeviceRegistration(
          token: token,
          platform: defaultTargetPlatform == TargetPlatform.iOS
              ? 'ios'
              : 'android',
          locale:
              _locale.state?.languageCode ??
              PlatformDispatcher.instance.locale.languageCode,
          appVersion: AppConfig.appVersion,
        ),
      );
      _registeredToken = token;
      await _prefs.saveTimeZone(formatOffset(DateTime.now().timeZoneOffset));
      await _prefs.turnOffSettlePush();
    } catch (error) {
      debugPrint('PushRegistrar: registering the token failed: $error');
    }
  }

  /// Removes this device from the server and invalidates its token. Called
  /// before signing out, while the session can still authorise the delete.
  /// Never throws.
  Future<void> unregister() async {
    try {
      final String? token = _registeredToken ?? await _gateway.getToken();
      if (token != null) {
        // Bounded, so signing out offline is not held up.
        await _tokens.delete(token).timeout(const Duration(seconds: 4));
      }
    } catch (error) {
      debugPrint('PushRegistrar: removing the token failed: $error');
    }
    await dropLocalToken();
  }

  /// Invalidates the token on this device only (the server rows are gone
  /// already, e.g. after account deletion).
  Future<void> dropLocalToken() async {
    _registeredToken = null;
    try {
      await _gateway.deleteToken();
    } catch (error) {
      debugPrint('PushRegistrar: deleteToken failed: $error');
    }
  }

  /// `+02:00` style offset, the form `notification_prefs.tz` stores.
  static String formatOffset(Duration offset) {
    final int minutes = offset.inMinutes;
    final String sign = minutes < 0 ? '-' : '+';
    final int abs = minutes.abs();
    final String h = (abs ~/ 60).toString().padLeft(2, '0');
    final String m = (abs % 60).toString().padLeft(2, '0');
    return '$sign$h:$m';
  }
}
