import '../../../../core/db/converters.dart' show ListType;
import '../entities/list_item.dart';
import '../entities/shopping_list.dart';
import '../suggestions/item_suggestions.dart';

/// Contract for reading and writing lists and their items, scoped to the
/// caller's active partnership (`CurrentPartnership`). Implemented by
/// [DriftListsRepository](../../data/repositories/drift_lists_repository.dart);
/// tests may provide a fake.
abstract class ListsRepository {
  /// Lists for the active partnership, live, ordered by position, with
  /// item counts, excluding soft-deleted.
  Stream<List<ShoppingList>> watchLists();

  /// The list with [listId], live, or `null` once it doesn't exist or is
  /// soft-deleted.
  Stream<ShoppingList?> watchList(String listId);

  /// Creates a list and, in the same write, its [items] in order (a
  /// template's), so it never shows up empty first.
  Future<ShoppingList> createList({
    required String name,
    String? icon,
    required ListType type,
    int? budgetMinor,
    List<String> items = const <String>[],
  });

  Future<void> renameList(String listId, {required String name, String? icon});

  /// Sets the list's budget in minor units, or clears it when [budgetMinor]
  /// is `null`. Negative values are rejected with an [ArgumentError].
  Future<void> setBudget(String listId, int? budgetMinor);

  Future<void> deleteList(String listId);

  Future<void> reorderLists(List<String> orderedIds);

  /// Items for [listId], live: unchecked first by position, then checked
  /// by position, excluding soft-deleted.
  Stream<List<ListItem>> watchItems(String listId);

  /// The item with [itemId], live, or `null` once it doesn't exist or is
  /// soft-deleted.
  Stream<ListItem?> watchItem(String itemId);

  /// Item texts added by the couple in the last
  /// [kSuggestionWindowDays] days across all lists (checked and
  /// soft-deleted included), newest first, bounded to
  /// [kSuggestionHistoryLimit] rows in SQL.
  Future<List<ItemHistoryEntry>> itemHistory();

  Future<ListItem> addItem(String listId, String text);

  Future<void> setChecked(String itemId, bool checked);

  Future<void> updateItem(
    String itemId, {
    String? text,
    String? description,
    String? url,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? estimatedCost,
    bool clearEstimatedCost = false,
    String? assignedTo,
    bool clearAssignee = false,
  });

  Future<void> deleteItem(String itemId);

  Future<void> reorderItems(String listId, List<String> orderedIds);

  /// Sets `is_purchased` (and `is_checked = true` when [purchased] is
  /// `true`) and emits
  /// [ItemPurchased](../events/item_purchased.dart) on `AppEventBus` when
  /// [purchased] is `true` and the item has a non-null `estimatedCost`.
  Future<void> markPurchased(String itemId, {required bool purchased});

  /// Sets `linkedTransactionId` on the item with [itemId], e.g. once
  /// `PurchaseToExpenseBridge`
  /// (../../../finance/data/purchase_to_expense_bridge.dart) has saved the
  /// expense created from it.
  Future<void> linkTransaction(String itemId, String transactionId);
}
