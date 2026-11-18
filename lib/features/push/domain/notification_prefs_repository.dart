import 'notification_prefs.dart';

/// Reads and writes the signed-in user's `notification_prefs` row.
abstract interface class NotificationPrefsRepository {
  /// The saved prefs, or the defaults when there is no row yet.
  Future<NotificationPrefs> load();

  /// Saves all fields, keeping the stored time zone.
  Future<void> save(NotificationPrefs prefs);

  /// Records the user's current UTC offset (for example `+02:00`), which
  /// the server uses to apply quiet hours in the user's local time.
  Future<void> saveTimeZone(String offset);
}
