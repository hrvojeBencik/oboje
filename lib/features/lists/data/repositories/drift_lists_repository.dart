import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/db/date_only.dart';
import '../../../../core/db/daos/lists_dao.dart';
import '../../../../core/events/app_event_bus.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/ids.dart';
import '../../domain/entities/list_item.dart';
import '../../domain/entities/shopping_list.dart';
import '../../domain/events/item_purchased.dart';
import '../../domain/repositories/lists_repository.dart';
import '../../domain/suggestions/item_suggestions.dart';
import '../combine_latest.dart';
import '../lists_dao_x.dart';
import '../mappers/list_mappers.dart';

/// [ListsRepository] backed by Drift via [ListsDao]; streams merge with
/// `watchCounts` via [combineLatest]. Read-before-write helpers: [ListsDaoX].
@LazySingleton(as: ListsRepository)
class DriftListsRepository implements ListsRepository {
  DriftListsRepository(this._db, this._current, this._clock, this._bus);

  final AppDatabase _db;
  final CurrentPartnership _current;
  final Clock _clock;
  final AppEventBus _bus;

  ListsDao get _dao => _db.listsDao;

  @override
  Stream<List<ShoppingList>> watchLists() {
    final partnershipId = _current.requirePartnershipId();
    return combineLatest(
      _dao.watchLists(partnershipId),
      _dao.watchCounts(partnershipId),
      (rows, counts) => [for (final row in rows) row.toEntity(counts[row.id])],
    );
  }

  @override
  Stream<ShoppingList?> watchList(String listId) {
    final partnershipId = _current.requirePartnershipId();
    return combineLatest(
      _dao.watchList(listId),
      _dao.watchCounts(partnershipId),
      (row, counts) => row?.toEntity(counts[row.id]),
    );
  }

  @override
  Future<ShoppingList> createList({
    required String name,
    String? icon,
    required ListType type,
    int? budgetMinor,
    List<String> items = const <String>[],
  }) async {
    _checkBudget(budgetMinor);
    final partnershipId = _current.requirePartnershipId();
    final now = _clock.now();
    final id = newId();
    await _db.transaction(() async {
      await _insertList(id, partnershipId, now, name, icon, type, budgetMinor);
      for (final String item in items) {
        await addItem(id, item);
      }
    });
    return (await _dao.getList(id))!.toEntity();
  }

  Future<void> _insertList(
    String id,
    String partnershipId,
    DateTime now,
    String name,
    String? icon,
    ListType type,
    int? budgetMinor,
  ) async {
    await _dao.upsertList(
      ListsCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        name: name,
        icon: Value(icon),
        type: type,
        budgetMinor: Value(budgetMinor),
        position: await _dao.nextListPosition(partnershipId),
      ),
    );
  }

  @override
  Future<void> renameList(
    String listId, {
    required String name,
    String? icon,
  }) async {
    final row = await _dao.requireList(listId);
    final updated = row.copyWith(
      name: name,
      icon: Value(icon),
      updatedAt: _clock.now(),
    );
    await _dao.upsertList(updated.toCompanion(false));
  }

  @override
  Future<void> setBudget(String listId, int? budgetMinor) async {
    _checkBudget(budgetMinor);
    final row = await _dao.requireList(listId);
    final updated = row.copyWith(
      budgetMinor: Value(budgetMinor),
      updatedAt: _clock.now(),
    );
    await _dao.upsertList(updated.toCompanion(false));
  }

  static void _checkBudget(int? budgetMinor) {
    if (budgetMinor != null && budgetMinor < 0) {
      throw ArgumentError.value(budgetMinor, 'budgetMinor', 'must be >= 0');
    }
  }

  @override
  Future<void> deleteList(String listId) =>
      _dao.softDeleteList(listId, _clock.now());

  @override
  Future<void> reorderLists(List<String> orderedIds) => _dao.reorderLists(
    _current.requirePartnershipId(),
    orderedIds,
    _clock.now(),
  );

  @override
  Stream<List<ListItem>> watchItems(String listId) => _dao
      .watchItems(listId)
      .map((rows) => [for (final row in rows) row.toEntity()]);

  @override
  Stream<ListItem?> watchItem(String itemId) =>
      _dao.watchItem(itemId).map((row) => row?.toEntity());

  @override
  Future<List<ItemHistoryEntry>> itemHistory() async {
    final rows = await _dao.getItemHistory(
      _current.requirePartnershipId(),
      _clock.now().subtract(const Duration(days: kSuggestionWindowDays)),
      limit: kSuggestionHistoryLimit,
    );
    return [
      for (final row in rows)
        ItemHistoryEntry(
          text: row.item.itemText,
          at: row.item.createdAt,
          listId: row.item.listId,
          listType: row.listType,
        ),
    ];
  }

  @override
  Future<ListItem> addItem(String listId, String text) async {
    final now = _clock.now();
    final id = newId();
    await _dao.upsertItem(
      ListItemsCompanion.insert(
        id: id,
        partnershipId: _current.requirePartnershipId(),
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        listId: listId,
        itemText: text,
        position: await _dao.nextItemPosition(listId),
      ),
    );
    return (await _dao.getItem(id))!.toEntity();
  }

  @override
  Future<void> setChecked(String itemId, bool checked) async {
    final row = await _dao.requireItem(itemId);
    final now = _clock.now();
    final updated = row.copyWith(
      isChecked: checked,
      checkedAt: Value(checked ? now : null),
      checkedBy: Value(checked ? _current.userId : null),
      updatedAt: now,
    );
    await _dao.upsertItem(updated.toCompanion(false));
  }

  @override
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
  }) async {
    final row = await _dao.requireItem(itemId);
    final updated = row.copyWith(
      itemText: text,
      description: optionalValue(description),
      url: optionalValue(url),
      dueDate: clearDueDate
          ? const Value(null)
          : optionalValue(dueDate == null ? null : dateOnly(dueDate)),
      estimatedCost: clearEstimatedCost
          ? const Value(null)
          : optionalValue(estimatedCost),
      assignedTo: clearAssignee ? const Value(null) : optionalValue(assignedTo),
      updatedAt: _clock.now(),
    );
    await _dao.upsertItem(updated.toCompanion(false));
  }

  @override
  Future<void> deleteItem(String itemId) =>
      _dao.softDeleteItem(itemId, _clock.now());

  @override
  Future<void> reorderItems(String listId, List<String> orderedIds) =>
      _dao.reorderItems(listId, orderedIds, _clock.now());

  @override
  Future<void> markPurchased(String itemId, {required bool purchased}) async {
    final row = await _dao.requireItem(itemId);
    final now = _clock.now();
    final updated = row.copyWith(
      isPurchased: purchased,
      isChecked: purchased ? true : row.isChecked,
      checkedAt: purchased ? Value(now) : Value(row.checkedAt),
      checkedBy: purchased ? Value(_current.userId) : Value(row.checkedBy),
      updatedAt: now,
    );
    await _dao.upsertItem(updated.toCompanion(false));

    if (purchased && row.estimatedCost != null) {
      final list = await _dao.requireList(row.listId);
      _bus.emit(
        ItemPurchased(
          itemId: row.id,
          listId: row.listId,
          listName: list.name,
          text: row.itemText,
          estimatedCost: row.estimatedCost!,
        ),
      );
    }
  }

  @override
  Future<void> linkTransaction(String itemId, String transactionId) =>
      _dao.linkTransaction(itemId, transactionId, _clock.now());
}
