import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime t = DateTime.utc(2026, 12, 1);

  CategoryRow category({int? budget}) => CategoryRow(
    id: 'c1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: t,
    updatedAt: t,
    name: 'Groceries',
    icon: 'cart',
    color: '#4A6B5D',
    kind: CategoryKind.expense,
    monthlyBudgetMinor: budget,
  );

  TransactionRow expense({DateTime? warrantyUntil}) => TransactionRow(
    id: 't1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: t,
    updatedAt: t,
    amount: 89900,
    type: TransactionType.expense,
    paidBy: Payer.user1,
    occurredOn: DateTime(2026, 12, 1),
    user1ShareBps: 5000,
    warrantyUntil: warrantyUntil,
  );

  test('monthly_budget_minor round-trips through remote JSON', () {
    final Map<String, Object?> json = category(budget: 40000).toRemoteJson();
    expect(json['monthly_budget_minor'], 40000);
    expect(RemoteJson.toCategoryRow(json).toRemoteJson(), json);
  });

  test('a 1.0 category without monthly_budget_minor has no budget', () {
    final Map<String, Object?> json = category().toRemoteJson()
      ..remove('monthly_budget_minor');
    expect(RemoteJson.toCategoryRow(json).monthlyBudgetMinor, isNull);
  });

  test('warranty_until is a plain calendar date on the wire', () {
    final Map<String, Object?> json = expense(
      warrantyUntil: DateTime(2028, 12, 1),
    ).toRemoteJson();
    expect(json['warranty_until'], '2028-12-01');
    final TransactionRow back = RemoteJson.toTransactionRow(json);
    expect(back.warrantyUntil, DateTime(2028, 12, 1));
    expect(back.toRemoteJson(), json);
  });

  test('a 1.0 transaction without warranty_until has none', () {
    final Map<String, Object?> json = expense().toRemoteJson()
      ..remove('warranty_until');
    expect(RemoteJson.toTransactionRow(json).warrantyUntil, isNull);
  });

  test('schema migration 11 -> 12 adds the columns and the links table, '
      'keeps rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE categories (id TEXT NOT NULL PRIMARY KEY, '
            'partnership_id TEXT NOT NULL, created_by TEXT NOT NULL, '
            'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, '
            'deleted_at INTEGER NULL, name TEXT NOT NULL, icon TEXT NOT NULL, '
            'color TEXT NOT NULL, kind TEXT NOT NULL)',
          );
          raw.execute(
            "INSERT INTO categories VALUES ('c1','p1','u1',1,1,NULL,"
            "'Groceries','cart','#4A6B5D','expense')",
          );
          raw.execute(
            'CREATE TABLE transactions (id TEXT NOT NULL PRIMARY KEY, '
            'partnership_id TEXT NOT NULL, created_by TEXT NOT NULL, '
            'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL, '
            'deleted_at INTEGER NULL, amount INTEGER NOT NULL, '
            'type TEXT NOT NULL, category_id TEXT NULL, fund_id TEXT NULL, '
            'paid_by TEXT NOT NULL, occurred_on INTEGER NOT NULL, '
            'note TEXT NULL, recurring_rule_id TEXT NULL, '
            'source_item_id TEXT NULL, user1_share_bps INTEGER NOT NULL '
            'DEFAULT 5000)',
          );
          raw.execute(
            "INSERT INTO transactions VALUES ('t1','p1','u1',1,1,NULL,500,"
            "'expense','c1',NULL,'user1',1,NULL,NULL,NULL,5000)",
          );
          raw.execute('PRAGMA user_version = 11');
        },
      ),
    );
    addTearDown(db.close);
    final CategoryRow c = (await db.select(db.categories).get()).single;
    expect(c.name, 'Groceries');
    expect(c.monthlyBudgetMinor, isNull);
    final TransactionRow tx = (await db.select(db.transactions).get()).single;
    expect(tx.amount, 500);
    expect(tx.warrantyUntil, isNull);
    await db
        .into(db.phoneCalendarLinks)
        .insert(
          PhoneCalendarLinksCompanion.insert(
            eventId: 'e1',
            partnershipId: 'p1',
            calendarId: 'cal',
            deviceEventId: 'd1',
            obojeFp: 'a',
            deviceFp: 'b',
            syncedAt: t,
          ),
        );
    expect(await db.select(db.phoneCalendarLinks).get(), hasLength(1));
    await (db.update(db.categories)..where((c) => c.id.equals('c1'))).write(
      const CategoriesCompanion(monthlyBudgetMinor: Value(30000)),
    );
    expect(
      (await db.select(db.categories).get()).single.monthlyBudgetMinor,
      30000,
    );
  });
}
