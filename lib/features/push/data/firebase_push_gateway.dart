import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:injectable/injectable.dart';

import '../domain/push_gateway.dart';
import '../domain/push_message.dart';

/// [PushGateway] on Firebase Cloud Messaging.
///
/// Uses `getToken` / `deleteToken` / `onTokenRefresh`, which firebase_messaging
/// 17 marks deprecated in favour of `register()` / `onRegistered`. Those
/// return a Firebase Installation ID for "direct send", not the classic FCM
/// registration token that the HTTP v1 `message.token` field (and
/// `notify-partner`) expects, so the classic calls stay on purpose.
///
/// Firebase is initialised lazily, on first use, from the native config
/// files (`google-services.json`, `GoogleService-Info.plist`), so there is
/// no `firebase_options.dart`. If that fails (config file missing) every
/// call degrades to "no push" instead of breaking the app.
///
/// Messages the server sends carry a `notification` block, so the OS shows
/// them itself while the app is in the background; while it is open iOS and
/// Android show nothing and [foregroundMessages] delivers them for an
/// in-app toast instead.
@LazySingleton(as: PushGateway, env: [Environment.prod])
class FirebasePushGateway implements PushGateway {
  Future<bool>? _init;

  Future<bool> _ensureInit() => _init ??= _initialize();

  Future<bool> _initialize() async {
    try {
      await Firebase.initializeApp();
      return true;
    } catch (error) {
      debugPrint('FirebasePushGateway: Firebase unavailable: $error');
      return false;
    }
  }

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  static PushPermission _map(AuthorizationStatus status) => switch (status) {
    AuthorizationStatus.notDetermined => PushPermission.notDetermined,
    AuthorizationStatus.denied ||
    AuthorizationStatus.deniedPermanently => PushPermission.denied,
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.granted,
  };

  @override
  Future<PushPermission> permission() async {
    if (!await _ensureInit()) return PushPermission.denied;
    final NotificationSettings settings = await _messaging
        .getNotificationSettings();
    return _map(settings.authorizationStatus);
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!await _ensureInit()) return PushPermission.denied;
    final NotificationSettings settings = await _messaging.requestPermission();
    return _map(settings.authorizationStatus);
  }

  @override
  Future<String?> getToken() async {
    if (!await _ensureInit()) return null;
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } catch (error) {
      // iOS without an APNs token yet (simulator, no network): the refresh
      // stream delivers it later.
      debugPrint('FirebasePushGateway: no token yet: $error');
      return null;
    }
  }

  @override
  Future<void> deleteToken() async {
    if (!await _ensureInit()) return;
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (error) {
      debugPrint('FirebasePushGateway: deleteToken failed: $error');
    }
  }

  @override
  Stream<String> get tokenRefresh async* {
    if (!await _ensureInit()) return;
    // ignore: deprecated_member_use
    yield* _messaging.onTokenRefresh;
  }

  @override
  Stream<PushMessage> get foregroundMessages async* {
    if (!await _ensureInit()) return;
    yield* FirebaseMessaging.onMessage.map(_toMessage);
  }

  @override
  Stream<String> get taps async* {
    if (!await _ensureInit()) return;
    final RemoteMessage? initial = await _messaging.getInitialMessage();
    final String? initialLink = initial?.data['link'] as String?;
    if (initialLink != null && initialLink.isNotEmpty) yield initialLink;
    await for (final RemoteMessage message
        in FirebaseMessaging.onMessageOpenedApp) {
      final String? link = message.data['link'] as String?;
      if (link != null && link.isNotEmpty) yield link;
    }
  }

  static PushMessage _toMessage(RemoteMessage message) => PushMessage(
    title: message.notification?.title ?? '',
    body: message.notification?.body ?? '',
    link: message.data['link'] as String?,
  );
}
