import 'legacy_list_items.dart';

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1);

  ListsCompanion list({int? budget}) => ListsCompanion.insert(
    id: 'l1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: now,
    updatedAt: now,
    name: 'Kitchen',
    type: ListType.complex,
    position: 0,
    budgetMinor: Value(budget),
  );

  Future<void> item(
    AppDatabase db,
    String id, {
    int? cost,
    bool checked = false,
  }) => db.listsDao.upsertItem(
    ListItemsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      listId: 'l1',
      itemText: id,
      position: 0,
      isChecked: Value(checked),
      estimatedCost: Value(cost),
    ),
  );

  test('budget_minor round-trips through remote JSON', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.listsDao.upsertList(list(budget: 300000));
    final ListRow row = (await db.listsDao.getList('l1'))!;
    final Map<String, Object?> json = row.toRemoteJson();
    expect(json['budget_minor'], 300000);
    expect(RemoteJson.toListRow(json).budgetMinor, 300000);

    json.remove('budget_minor');
    expect(RemoteJson.toListRow(json).budgetMinor, isNull);
  });

  test('editing only the budget sends only that column', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.listsDao.upsertList(list());
    for (final OutboxRow r in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(r.seq);
    }

    final ListRow before = (await db.listsDao.getList('l1'))!;
    await db.listsDao.upsertList(
      before
          .copyWith(
            budgetMinor: const Value(5000),
            updatedAt: now.add(const Duration(minutes: 1)),
          )
          .toCompanion(false),
    );
    final OutboxRow queued = (await db.outboxDao.pending()).single;
    expect(queued.op, OutboxOp.update);
    expect((jsonDecode(queued.payload) as Map<String, dynamic>).keys.toSet(), {
      'id',
      'updated_at',
      'budget_minor',
    });

    final ListRow edited = (await db.listsDao.getList('l1'))!;
    expect(edited.budgetMinor, 5000);
    await db.listsDao.upsertList(
      edited
          .copyWith(
            budgetMinor: const Value(null),
            updatedAt: now.add(const Duration(minutes: 2)),
          )
          .toCompanion(false),
    );
    expect((await db.listsDao.getList('l1'))!.budgetMinor, isNull);
  });

  test('watchCounts sums planned over all items, spent over checked', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.listsDao.upsertList(list(budget: 10000));
    await item(db, 'a', cost: 1000);
    await item(db, 'b', cost: 2500, checked: true);
    await item(db, 'c');
    final counts = (await db.listsDao.watchCounts('p1').first)['l1']!;
    expect(counts.planned, 3500);
    expect(counts.spent, 2500);
    expect(counts.total, 3);
  });

  test('schema migration 2 -> 3 adds lists.budget_minor, keeps rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE lists (
              id TEXT NOT NULL PRIMARY KEY,
              partnership_id TEXT NOT NULL,
              created_by TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              deleted_at INTEGER NULL,
              name TEXT NOT NULL,
              icon TEXT NULL,
              type TEXT NOT NULL,
              position INTEGER NOT NULL
            )
          ''');
          raw.execute(
            "INSERT INTO lists VALUES ('old','p','u',1,1,NULL,'Old',NULL,"
            "'simple',0)",
          );
          // `events` as it was before version 4 (the 3 -> 4 step adds
          // the repeat columns to it).
          raw.execute('''
              CREATE TABLE events (
                id TEXT NOT NULL PRIMARY KEY,
                partnership_id TEXT NOT NULL,
                created_by TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL,
                title TEXT NOT NULL,
                starts_at INTEGER NOT NULL,
                ends_at INTEGER NULL,
                all_day INTEGER NOT NULL DEFAULT 0,
                location TEXT NULL,
                category TEXT NULL,
                reminder_minutes INTEGER NULL,
                is_pinned INTEGER NOT NULL DEFAULT 0
              )
            ''');
          raw.execute(kListItemsV4Sql);
          raw.execute(kPartnershipsV5Sql);
          raw.execute(kRecurringRulesV6Sql);
          raw.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(db.close);

    final ListRow row = (await db.select(db.lists).get()).single;
    expect(row.name, 'Old');
    expect(row.budgetMinor, isNull);
    await db.customStatement(
      "UPDATE lists SET budget_minor = 100 WHERE id = 'old'",
    );
    expect((await db.select(db.lists).get()).single.budgetMinor, 100);
  });
}
