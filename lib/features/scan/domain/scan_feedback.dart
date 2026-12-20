/// Which scan a [ScanFeedback] is about.
enum ScanKind { receipt, list }

/// The user's thumbs up or down on a scan result.
enum ScanRating { up, down }

/// One user's rating of one scan result, with an optional comment, so we can
/// see how scanning works across shops, handwriting and languages.
///
/// [id] is generated on the device for each scan, so changing the thumb or
/// adding a comment later updates the same row instead of adding another.
/// Nothing from the photo itself is stored: only [outcome] (what the parser
/// found) and [items] (how many list items it found).
class ScanFeedback {
  const ScanFeedback({
    required this.id,
    required this.kind,
    required this.rating,
    this.comment,
    this.outcome,
    this.items,
    this.platform,
    this.locale,
    this.appVersion,
  });

  /// The most characters of [comment] that are kept.
  static const int maxCommentLength = 1000;

  final String id;
  final ScanKind kind;
  final ScanRating rating;
  final String? comment;

  /// What the scan found: `found` | `partial` | `none` for receipts,
  /// `found` | `none` for lists (the same values as `scan.finished`).
  final String? outcome;

  /// How many items a list scan found (null for receipts).
  final int? items;

  /// `ios` | `android`.
  final String? platform;

  /// The app's language code, e.g. `hr`.
  final String? locale;
  final String? appVersion;

  ScanFeedback copyWith({ScanRating? rating, String? comment}) => ScanFeedback(
    id: id,
    kind: kind,
    rating: rating ?? this.rating,
    comment: comment ?? this.comment,
    outcome: outcome,
    items: items,
    platform: platform,
    locale: locale,
    appVersion: appVersion,
  );
}
