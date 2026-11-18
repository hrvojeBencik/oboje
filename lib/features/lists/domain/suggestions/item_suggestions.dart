import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/util/locale_case.dart';

/// One past item text from the couple's history (any list, checked or
/// soft-deleted included), with when it was added.
class ItemHistoryEntry {
  const ItemHistoryEntry({
    required this.text,
    required this.at,
    this.listId,
    this.listType,
  });

  final String text;
  final DateTime at;

  /// The list the item was added to, when known.
  final String? listId;

  /// That list's type, when known.
  final ListType? listType;
}

/// Score added to a text that was seen in the current list: large enough
/// to put it above anything that only appeared in other lists.
const double kCurrentListBoost = 1000;

/// How far back history counts, in days.
const int kSuggestionWindowDays = 180;

/// Upper bound on history rows read for suggestions.
const int kSuggestionHistoryLimit = 500;

/// Maximum number of suggestions shown at once.
const int kMaxSuggestions = 5;

final RegExp _whitespace = RegExp(r'\s+');

/// Trimmed, whitespace-collapsed, lower-cased and diacritic-folded [text]:
/// the key suggestions are matched and de-duplicated on.
String normalizeItemText(String text) {
  final String collapsed = text.trim().replaceAll(_whitespace, ' ');
  return foldAccents(collapsed);
}

class _Bucket {
  _Bucket(this.display, this.latest);

  String display;
  DateTime latest;
  int count = 0;
  double boost = 0;
  bool inCurrent = false;

  double get score => count + boost + (inCurrent ? kCurrentListBoost : 0);
}

/// Up to [limit] item texts to suggest, best first.
///
/// History is grouped by [normalizeItemText]; each group scores
/// `count + recency`, where every occurrence adds a recency boost of up to
/// 1 that fades linearly to 0 over [kSuggestionWindowDays]. Groups equal to
/// an item in [existing] (the list's unchecked items) are dropped, as are
/// entries older than the window. Texts seen in [currentListId] get
/// [kCurrentListBoost], so they come first; with an empty query, texts seen
/// only in lists of another type than [currentListType] are left out. A non-empty [query] keeps only groups
/// that contain it (diacritic and case-insensitive), prefix matches first.
/// The shown text is the most recent spelling.
List<String> rankItemSuggestions({
  required Iterable<ItemHistoryEntry> history,
  required Iterable<String> existing,
  required DateTime now,
  String query = '',
  int limit = kMaxSuggestions,
  String? currentListId,
  ListType? currentListType,
}) {
  final Set<String> excluded = <String>{
    for (final String e in existing) normalizeItemText(e),
  };
  final String q = normalizeItemText(query);
  final Map<String, _Bucket> buckets = <String, _Bucket>{};
  for (final ItemHistoryEntry entry in history) {
    final String key = normalizeItemText(entry.text);
    if (key.isEmpty || excluded.contains(key)) continue;
    if (q.isNotEmpty && !key.contains(q)) continue;
    final bool inCurrent =
        currentListId != null && entry.listId == currentListId;
    // With an empty field, only lists of the current list's type feed the
    // "Often added" chips; typing may still match any list.
    if (q.isEmpty &&
        !inCurrent &&
        currentListType != null &&
        entry.listType != null &&
        entry.listType != currentListType) {
      continue;
    }
    final double ageDays = now.difference(entry.at).inHours / 24;
    if (ageDays > kSuggestionWindowDays) continue;
    final double boost = (1 - ageDays / kSuggestionWindowDays).clamp(0.0, 1.0);
    final String shown = entry.text.trim().replaceAll(_whitespace, ' ');
    final _Bucket b = buckets.putIfAbsent(key, () => _Bucket(shown, entry.at));
    b.count++;
    b.boost += boost;
    if (inCurrent) b.inCurrent = true;
    if (entry.at.isAfter(b.latest)) {
      b.latest = entry.at;
      b.display = shown;
    }
  }
  final List<MapEntry<String, _Bucket>> ranked = buckets.entries.toList()
    ..sort((a, b) {
      if (q.isNotEmpty) {
        final bool ap = a.key.startsWith(q);
        final bool bp = b.key.startsWith(q);
        if (ap != bp) return ap ? -1 : 1;
      }
      final int byScore = b.value.score.compareTo(a.value.score);
      if (byScore != 0) return byScore;
      final int byRecent = b.value.latest.compareTo(a.value.latest);
      return byRecent != 0 ? byRecent : a.key.compareTo(b.key);
    });
  return <String>[for (final e in ranked.take(limit)) e.value.display];
}
