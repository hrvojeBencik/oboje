/// One device's push registration, stored per user in `device_tokens`.
class DeviceRegistration {
  const DeviceRegistration({
    required this.token,
    required this.platform,
    required this.locale,
    required this.appVersion,
  });

  final String token;

  /// `ios` or `android`.
  final String platform;
  final String locale;
  final String appVersion;
}

/// Server-side list of this user's devices that can receive push.
abstract interface class DeviceTokenRepository {
  /// Creates or refreshes the row for [registration.token], owned by the
  /// signed-in user.
  Future<void> upsert(DeviceRegistration registration);

  /// Removes [token] (sign-out, notifications turned off).
  Future<void> delete(String token);
}
