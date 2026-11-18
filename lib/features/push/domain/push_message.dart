/// A push notification as the app sees it: what the server wrote
/// (`notify-partner`) and the `oboje://` link carried in its data payload.
class PushMessage {
  const PushMessage({required this.title, required this.body, this.link});

  final String title;
  final String body;

  /// An `oboje://` link (see `DeepLinkParser`), or `null`.
  final String? link;

  @override
  bool operator ==(Object other) =>
      other is PushMessage &&
      other.title == title &&
      other.body == body &&
      other.link == link;

  @override
  int get hashCode => Object.hash(title, body, link);
}

/// The OS-level notification permission.
enum PushPermission { notDetermined, denied, granted }
