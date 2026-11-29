import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/events/app_event_bus.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/lists/data/repositories/drift_lists_repository.dart';

import 'legacy_list_items.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1);

  test('checked_by round-trips through remote JSON', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.listsDao.upsertItem(
      ListItemsCompanion.insert(
        id: 'i1',
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        listId: 'l1',
        itemText: 'Milk',
        position: 0,
        isChecked: const Value(true),
        checkedAt: Value(now),
        checkedBy: const Value('u2'),
      ),
    );
    final ListItemRow row = (await db.listsDao.getItem('i1'))!;
    final Map<String, Object?> json = row.toRemoteJson();
    expect(json['checked_by'], 'u2');
    expect(RemoteJson.toListItemRow(json).toRemoteJson(), json);

    json.remove('checked_by'); // row from before the column existed
    expect(RemoteJson.toListItemRow(json).checkedBy, isNull);
  });

  test('schema migration 4 -> 5 adds list_items.checked_by', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE list_items (
              id TEXT NOT NULL PRIMARY KEY,
              partnership_id TEXT NOT NULL,
              created_by TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              deleted_at INTEGER NULL,
              list_id TEXT NOT NULL,
              text TEXT NOT NULL,
              is_checked INTEGER NOT NULL DEFAULT 0,
              checked_at INTEGER NULL,
              position INTEGER NOT NULL,
              description TEXT NULL,
              url TEXT NULL,
              due_date INTEGER NULL,
              estimated_cost INTEGER NULL,
              assigned_to TEXT NULL,
              is_purchased INTEGER NOT NULL DEFAULT 0,
              linked_transaction_id TEXT NULL
            )
          ''');
          raw.execute(
            'INSERT INTO list_items (id, partnership_id, created_by, '
            'created_at, updated_at, list_id, text, position) VALUES '
            "('old','p','u',1,1,'l','Old',0)",
          );
          raw.execute(kEventsV7Sql);
          raw.execute(kPartnershipsV5Sql);
          raw.execute(kRecurringRulesV6Sql);
          raw.execute('PRAGMA user_version = 4');
        },
      ),
    );
    addTearDown(db.close);
    final ListItemRow row = (await db.select(db.listItems).get()).single;
    expect(row.itemText, 'Old');
    expect(row.checkedBy, isNull);
  });

  test('check and uncheck set and clear checked_by in the patch', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    final DriftListsRepository repo = DriftListsRepository(
      db,
      CurrentPartnership()..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      ),
      FixedClock(now),
      AppEventBus(),
    );
    final list = await repo.createList(name: 'G', type: ListType.simple);
    final item = await repo.addItem(list.id, 'Milk');

    Future<Map<String, dynamic>> lastPatch() async {
      final pending = await db.outboxDao.pendingForRow('list_items', item.id);
      return jsonDecode(pending.last.payload) as Map<String, dynamic>;
    }

    await repo.setChecked(item.id, true);
    Map<String, dynamic> patch = await lastPatch();
    expect(patch['is_checked'], true);
    expect(patch['checked_at'], isNotNull);
    expect(patch['checked_by'], 'u1');
    expect(patch.containsKey('text'), isFalse);
    expect((await repo.watchItem(item.id).first)!.checkedBy, 'u1');

    await repo.setChecked(item.id, false);
    patch = await lastPatch();
    expect(patch['is_checked'], false);
    expect(patch['checked_at'], isNull);
    expect(patch.containsKey('checked_by'), isTrue);
    expect(patch['checked_by'], isNull);

    await repo.markPurchased(item.id, purchased: true);
    expect((await lastPatch())['checked_by'], 'u1');
  });
}
