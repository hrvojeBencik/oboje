/// What a thank-you is for. [wire] is the `target_kind` stored and synced.
enum ThanksKind {
  /// Items the partner ticked off; the target is the newest item.
  listItems('list_items'),

  /// An expense the partner logged.
  transaction('transaction'),

  /// An event the partner added.
  event('event');

  const ThanksKind(this.wire);

  final String wire;

  static ThanksKind? fromWire(String value) {
    for (final ThanksKind kind in values) {
      if (kind.wire == value) return kind;
    }
    return null;
  }
}

/// The key under which one thank-you target is remembered: lets a screen
/// tell in O(1) whether the user already thanked for it.
String thanksKey(ThanksKind kind, String targetId) => '${kind.wire}:$targetId';
