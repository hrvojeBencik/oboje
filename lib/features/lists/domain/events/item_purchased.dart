/// Raised on `AppEventBus` by
/// [ListsRepository.markPurchased](../repositories/lists_repository.dart)
/// when an item with a non-null `estimatedCost` is marked purchased. M3's
/// finance module subscribes to create the corresponding expense.
class ItemPurchased {
  const ItemPurchased({
    required this.itemId,
    required this.listId,
    required this.listName,
    required this.text,
    required this.estimatedCost,
  });

  final String itemId;
  final String listId;
  final String listName;
  final String text;
  final int estimatedCost;
}
