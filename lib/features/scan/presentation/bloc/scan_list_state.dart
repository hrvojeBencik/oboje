import 'package:freezed_annotation/freezed_annotation.dart';

part 'scan_list_state.freezed.dart';

/// One candidate item parsed from a photo of a paper list, editable in
/// `ScanListReviewSheet` before being added.
@freezed
abstract class ScannedListItem with _$ScannedListItem {
  const factory ScannedListItem({
    required int id,
    required String text,
    @Default(true) bool selected,
  }) = _ScannedListItem;
}

/// UI state for `ScanListCubit` (scan_list_cubit.dart).
@freezed
sealed class ScanListState with _$ScanListState {
  /// Text recognition is running on the picked photo.
  const factory ScanListState.reading() = ScanListReading;

  /// No usable items were found in the photo (or recognition failed).
  const factory ScanListState.empty() = ScanListEmpty;

  /// Detected items are ready to edit, untick and add to the list.
  const factory ScanListState.review({
    required List<ScannedListItem> items,
    @Default(false) bool adding,
    @Default(false) bool addFailed,
  }) = ScanListReview;

  /// The selected items were added to the list; the sheet pops with [count].
  const factory ScanListState.added({required int count}) = ScanListAdded;
}

extension ScanListReviewX on ScanListReview {
  /// Non-empty trimmed texts of every checked item, in order.
  List<String> get selectedTexts => <String>[
    for (final ScannedListItem item in items)
      if (item.selected && item.text.trim().isNotEmpty) item.text.trim(),
  ];

  /// How many items will be added when the user taps the primary button.
  int get selectedCount => selectedTexts.length;
}
