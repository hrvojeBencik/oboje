import 'package:freezed_annotation/freezed_annotation.dart';

part 'item_suggestions_state.freezed.dart';

/// Chips shown above an add-item field. [query] is the (trimmed) text they
/// were computed for; empty means the "Often added" set.
@freezed
abstract class ItemSuggestionsState with _$ItemSuggestionsState {
  const factory ItemSuggestionsState({
    @Default(<String>[]) List<String> suggestions,
    @Default('') String query,
  }) = _ItemSuggestionsState;
}
