import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show ListType;

part 'shopping_list.freezed.dart';

/// A shared list (simple checklist or complex planning list). [openCount],
/// [totalCount] and [estimatedTotal] are computed by
/// [ListsRepository](../repositories/lists_repository.dart) from the
/// list's (unchecked) items, not stored on the row itself. Named
/// `ShoppingList` to avoid clashing with `dart:core`'s `List`.
@freezed
abstract class ShoppingList with _$ShoppingList {
  const factory ShoppingList({
    required String id,
    required String name,
    String? icon,
    required ListType type,
    required int position,
    required String createdBy,
    required DateTime updatedAt,
    @Default(0) int openCount,
    @Default(0) int totalCount,
    int? estimatedTotal,

    /// Optional budget in minor units; [plannedTotal] and [spentTotal]
    /// are the sums of item prices (all items / checked items).
    int? budgetMinor,
    @Default(0) int plannedTotal,
    @Default(0) int spentTotal,
  }) = _ShoppingList;
}
