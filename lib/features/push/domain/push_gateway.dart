import 'push_message.dart';

/// The push provider (Firebase Cloud Messaging) behind an interface, so
/// token handling and message routing are testable without platform
/// channels. `FirebasePushGateway` is the real one (`Environment.prod`);
/// `FakePushGateway` (`core/testing`) is for tests.
///
/// Nothing here asks the user for anything except [requestPermission].
abstract interface class PushGateway {
  /// The current OS permission, without prompting.
  Future<PushPermission> permission();

  /// Shows the system prompt (if it can still be shown) and returns the
  /// resulting permission.
  Future<PushPermission> requestPermission();

  /// This device's push token, or `null` when none is available (no
  /// permission, no network, simulator without APNs).
  Future<String?> getToken();

  /// Invalidates the token on this device.
  Future<void> deleteToken();

  /// A new token after the provider rotated it.
  Stream<String> get tokenRefresh;

  /// Messages that arrive while the app is open.
  Stream<PushMessage> get foregroundMessages;

  /// The `oboje://` link of a notification the user tapped, from the
  /// background or (once, first) the one that cold-started the app.
  Stream<String> get taps;
}
