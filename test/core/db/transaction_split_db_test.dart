import 'legacy_list_items.dart';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime stamp = DateTime.utc(2026, 3, 1, 12);

  group('user1_share_bps in remote JSON', () {
    test('is written and read back', () {
      final TransactionRow row = TransactionRow(
        id: 't',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        amount: 100,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 3, 5),
        user1ShareBps: 6000,
      );
      final Map<String, Object?> json = row.toRemoteJson();
      expect(json['user1_share_bps'], 6000);
      expect(RemoteJson.toTransactionRow(json).user1ShareBps, 6000);
    });

    test('a remote row without the field reads as 5000', () {
      final Map<String, Object?> json = TransactionRow(
        id: 't',
        partnershipId: 'p',
        createdBy: 'u',
        createdAt: stamp,
        updatedAt: stamp,
        amount: 100,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 3, 5),
        user1ShareBps: 6000,
      ).toRemoteJson()..remove('user1_share_bps');
      expect(RemoteJson.toTransactionRow(json).user1ShareBps, 5000);
    });
  });

  group('schema migration 1 -> 2', () {
    test('adds user1_share_bps with default 5000 and keeps old rows', () async {
      final AppDatabase db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            // The version-1 shape of `transactions`, with one old row.
            raw.execute('''
              CREATE TABLE transactions (
                id TEXT NOT NULL PRIMARY KEY,
                partnership_id TEXT NOT NULL,
                created_by TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                updated_at INTEGER NOT NULL,
                deleted_at INTEGER NULL,
                amount INTEGER NOT NULL,
                type TEXT NOT NULL,
                category_id TEXT NULL,
                fund_id TEXT NULL,
                paid_by TEXT NOT NULL,
                occurred_on INTEGER NOT NULL,
                note TEXT NULL,
                recurring_rule_id TEXT NULL,
                source_item_id TEXT NULL
              )
            ''');
            raw.execute(
              "INSERT INTO transactions VALUES ('old','p','u',1,1,NULL,"
              "1000,'expense',NULL,NULL,'user1',1,NULL,NULL,NULL)",
            );
            // `lists` exists in every real version-1 database; the later
            // 2 -> 3 step alters it.
            raw.execute(
              'CREATE TABLE lists (id TEXT NOT NULL PRIMARY KEY, '
              'partnership_id TEXT NOT NULL, created_by TEXT NOT NULL, '
              'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, '
              'deleted_at INTEGER NULL, name TEXT NOT NULL, icon TEXT NULL, '
              'type TEXT NOT NULL, position INTEGER NOT NULL)',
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
            raw.execute('PRAGMA user_version = 1');
          },
        ),
      );
      addTearDown(db.close);

      final List<QueryRow> old = await db
          .customSelect('SELECT user1_share_bps FROM transactions')
          .get();
      expect(old.single.read<int>('user1_share_bps'), 5000);

      final List<TransactionRow> rows = await db.select(db.transactions).get();
      expect(rows.single.user1ShareBps, 5000);
      expect(rows.single.amount, 1000);
    });

    test('rejects a share outside 0..10000', () async {
      final AppDatabase db = AppDatabase.forTesting();
      addTearDown(db.close);
      await expectLater(
        db.customStatement(
          'INSERT INTO transactions (id, partnership_id, created_by, '
          'created_at, updated_at, amount, type, paid_by, occurred_on, '
          "user1_share_bps) VALUES ('x','p','u',1,1,1,'expense','user1',1,"
          '10001)',
        ),
        throwsA(anything),
      );
    });
  });
}
