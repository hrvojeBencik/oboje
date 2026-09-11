import 'package:injectable/injectable.dart';

/// Remembers which list an item was most recently added to — from the
/// quick-add sheet or a list's own detail screen — so the quick-add
/// sheet can preselect it next time. In-memory only; resets on app
/// restart, and is never scoped to a particular partnership.
@lazySingleton
class LastUsedList {
  String? _listId;

  /// The most recently used list's id, or `null` if none yet.
  String? get listId => _listId;

  /// Records [listId] as the most recently used list.
  void set(String listId) => _listId = listId;
}
