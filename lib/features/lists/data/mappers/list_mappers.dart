/// Row ↔ entity mapping for the lists feature, kept out of
/// `DriftListsRepository` to keep that file within its line budget.
library;

import '../../../../core/db/app_database.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/entities/shopping_list.dart';

/// The per-list counts [ListsDao.watchCounts](../../../../core/db/daos/lists_dao.dart)
/// emits, keyed by list id.
typedef ListCounts = ({
  int open,
  int total,
  int estimated,
  int planned,
  int spent,
});

/// Extension on [ListRow].
extension ListRowMapper on ListRow {
  /// Converts this row to a [ShoppingList], filling `openCount`,
  /// `totalCount` and `estimatedTotal` from [counts] (all zero when this
  /// list has no items and so no entry in the counts map).
  ShoppingList toEntity([ListCounts? counts]) => ShoppingList(
    id: id,
    name: name,
    icon: icon,
    type: type,
    position: position,
    createdBy: createdBy,
    updatedAt: updatedAt,
    openCount: counts?.open ?? 0,
    totalCount: counts?.total ?? 0,
    estimatedTotal: counts?.estimated ?? 0,
    budgetMinor: budgetMinor,
    plannedTotal: counts?.planned ?? 0,
    spentTotal: counts?.spent ?? 0,
  );
}

/// Extension on [ListItemRow].
extension ListItemRowMapper on ListItemRow {
  ListItem toEntity() => ListItem(
    id: id,
    listId: listId,
    text: itemText,
    isChecked: isChecked,
    checkedAt: checkedAt,
    checkedBy: checkedBy,
    position: position,
    createdBy: createdBy,
    updatedAt: updatedAt,
    description: description,
    url: url,
    dueDate: dueDate,
    estimatedCost: estimatedCost,
    assignedTo: assignedTo,
    isPurchased: isPurchased,
    linkedTransactionId: linkedTransactionId,
  );
}
