/// A push notification as the app sees it: what the server wrote
/// (`notify-partner`) and the `oboje://` link carried in its data payload.
class PushMessage {
  const PushMessage({
    required this.title,
    required this.body,
    this.link,
    this.kind,
  });

  final String title;
  final String body;

  /// An `oboje://` link (see `DeepLinkParser`), or `null`.
  final String? link;

  /// What `notify-partner` put in the data payload's `kind` (a change kind
  /// such as `list_add`, or `digest`); `null` for anything else.
  final String? kind;

  /// Whether this reports what the partner just did. The screens already
  /// update live from sync, so while the app is open it needs no banner.
  bool get isPartnerActivity => kind != null;

  @override
  bool operator ==(Object other) =>
      other is PushMessage &&
      other.title == title &&
      other.body == body &&
      other.link == link &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(title, body, link, kind);
}

/// The OS-level notification permission.
enum PushPermission { notDetermined, denied, granted }
