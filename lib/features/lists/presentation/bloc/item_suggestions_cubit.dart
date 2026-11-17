import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/util/clock.dart';
import '../../domain/suggestions/item_suggestions.dart';
import '../../domain/usecases/get_item_history_use_case.dart';
import 'item_suggestions_state.dart';

/// Suggestion chips for the add-item fields: loads the couple's bounded
/// item history once, then ranks it locally for each [update].
@injectable
class ItemSuggestionsCubit extends Cubit<ItemSuggestionsState> {
  ItemSuggestionsCubit(this._history, this._clock)
    : super(const ItemSuggestionsState());

  final GetItemHistoryUseCase _history;
  final Clock _clock;

  List<ItemHistoryEntry> _entries = const <ItemHistoryEntry>[];
  String _query = '';
  List<String> _existing = const <String>[];

  Future<void> load() async {
    try {
      _entries = await _history();
    } catch (_) {
      _entries = const <ItemHistoryEntry>[];
    }
    if (!isClosed) _emit();
  }

  /// Recomputes the chips for [query] (the field's text) leaving out
  /// [existing] (the list's unchecked item texts).
  void update({required String query, required List<String> existing}) {
    _query = query.trim();
    _existing = existing;
    _emit();
  }

  void _emit() {
    final List<String> next = rankItemSuggestions(
      history: _entries,
      existing: _existing,
      now: _clock.now(),
      query: _query,
    );
    if (next.length == state.suggestions.length &&
        _query == state.query &&
        _sameItems(next, state.suggestions)) {
      return;
    }
    emit(ItemSuggestionsState(suggestions: next, query: _query));
  }

  static bool _sameItems(List<String> a, List<String> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
