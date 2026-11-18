import 'push_message.dart';

/// What `PushCoordinator` needs from the screen.
abstract interface class PushUi {
  /// Whether the user is already looking at what [link] points to.
  bool isViewing(String link);

  /// Shows a notification that arrived in the foreground as an in-app
  /// toast (not a system banner).
  void showToast(PushMessage message);
}
