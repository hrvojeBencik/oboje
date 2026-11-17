import 'package:freezed_annotation/freezed_annotation.dart';

part 'list_item.freezed.dart';

/// An item within a [ShoppingList](shopping_list.dart). Simple lists only
/// populate [text], [isChecked] and [position]; the remaining fields are
/// complex-list only.
@freezed
abstract class ListItem with _$ListItem {
  const factory ListItem({
    required String id,
    required String listId,
    required String text,
    required bool isChecked,
    DateTime? checkedAt,
    String? checkedBy,
    required int position,
    required String createdBy,
    required DateTime updatedAt,
    String? description,
    String? url,
    DateTime? dueDate,
    int? estimatedCost,
    String? assignedTo,
    @Default(false) bool isPurchased,
    String? linkedTransactionId,
  }) = _ListItem;
}
