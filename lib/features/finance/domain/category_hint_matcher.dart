import '../../lists/domain/suggestions/item_suggestions.dart'
    show normalizeItemText;
import 'entities/category.dart';

/// The id of the category in [categories] that best matches one of
/// [hints] (case- and diacritic-insensitive), or `null` if none does.
///
/// Hints are tried in order; for each, an exact name match wins over a
/// category whose name merely contains the hint (so "Groceries & food"
/// still matches "groceries").
String? matchCategoryByHints(List<Category> categories, List<String> hints) {
  final List<(String, String)> named = <(String, String)>[
    for (final Category c in categories) (c.id, normalizeItemText(c.name)),
  ];
  for (final String raw in hints) {
    final String hint = normalizeItemText(raw);
    if (hint.isEmpty) continue;
    for (final (String id, String name) in named) {
      if (name == hint) return id;
    }
    for (final (String id, String name) in named) {
      if (name.contains(hint)) return id;
    }
  }
  return null;
}
