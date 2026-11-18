import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart' show ListType;

void main() {
  final DateTime now = DateTime.utc(2026, 6, 1);

  Future<void> insert(
    AppDatabase db,
    String id,
    String text, {
    String partnership = 'p1',
    int daysAgo = 1,
    bool checked = false,
    bool deleted = false,
  }) {
    final DateTime at = now.subtract(Duration(days: daysAgo));
    return db.listsDao.upsertItem(
      ListItemsCompanion.insert(
        id: id,
        partnershipId: partnership,
        createdBy: 'u1',
        createdAt: at,
        updatedAt: at,
        listId: 'l1',
        itemText: text,
        position: 0,
        isChecked: Value(checked),
        deletedAt: Value(deleted ? at : null),
      ),
    );
  }

  test('history is bounded in SQL, newest first, windowed, scoped', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    for (int i = 0; i < 10; i++) {
      await insert(db, 'i$i', 'Item $i', daysAgo: i + 1);
    }
    await insert(db, 'checked', 'Checked', daysAgo: 20, checked: true);
    await insert(db, 'gone', 'Deleted', daysAgo: 21, deleted: true);
    await insert(db, 'old', 'Ancient', daysAgo: 400);
    await insert(db, 'other', 'Theirs', partnership: 'p2');

    final DateTime since = now.subtract(const Duration(days: 180));
    final List<({ListItemRow item, ListType? listType})> all = await db.listsDao
        .getItemHistory('p1', since, limit: 100);
    final List<String> ids = all.map((r) => r.item.id).toList();
    expect(ids, isNot(contains('old')));
    expect(ids, isNot(contains('other')));
    expect(ids, containsAll(['checked', 'gone']));
    expect(all, hasLength(12));
    expect(ids.first, 'i0');

    final List<({ListItemRow item, ListType? listType})> bounded = await db
        .listsDao
        .getItemHistory('p1', since, limit: 4);
    expect(bounded.map((r) => r.item.id), ['i0', 'i1', 'i2', 'i3']);
  });
}
