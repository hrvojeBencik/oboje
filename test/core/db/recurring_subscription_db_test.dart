import 'legacy_list_items.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';

void main() {
  final DateTime t = DateTime.utc(2026, 1, 1);

  RecurringRuleRow row({bool isSubscription = false}) => RecurringRuleRow(
    id: 'r1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: t,
    updatedAt: t,
    amount: 1299,
    type: TransactionType.expense,
    paidBy: Payer.shared,
    frequency: Frequency.monthly,
    nextRunOn: DateTime(2026, 2, 1),
    isActive: true,
    isSubscription: isSubscription,
  );

  test('is_subscription round-trips through remote JSON', () {
    final Map<String, Object?> json = row(isSubscription: true).toRemoteJson();
    expect(json['is_subscription'], true);
    expect(RemoteJson.toRecurringRuleRow(json).isSubscription, isTrue);
  });

  test('a rule written by 1.0 (no is_subscription) is not a subscription', () {
    final Map<String, Object?> json = row().toRemoteJson()
      ..remove('is_subscription');
    expect(RemoteJson.toRecurringRuleRow(json).isSubscription, isFalse);
  });

  test('addRule and updateRule keep the subscription flag', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    final CurrentPartnership current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    final DriftFinanceRepository repository = DriftFinanceRepository(
      db,
      current,
      FixedClock(t),
    );
    final RecurringRule added = await repository.addRule(
      amount: 1299,
      type: TransactionType.expense,
      paidBy: Payer.shared,
      frequency: Frequency.monthly,
      nextRunOn: DateTime(2026, 2, 1),
      isSubscription: true,
    );
    expect(added.isSubscription, isTrue);

    await repository.updateRule(added.id, isSubscription: false);
    final RecurringRule updated = (await repository.watchRules().first).single;
    expect(updated.isSubscription, isFalse);
  });

  test('schema migration 6 -> 7 adds recurring_rules.is_subscription, keeps '
      'rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE recurring_rules (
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
              note TEXT NULL,
              frequency TEXT NOT NULL,
              next_run_on INTEGER NOT NULL,
              is_active INTEGER NOT NULL DEFAULT 1
            )
          ''');
          raw.execute(
            'INSERT INTO recurring_rules (id, partnership_id, created_by, '
            'created_at, updated_at, amount, type, paid_by, frequency, '
            'next_run_on) '
            "VALUES ('old','p1','u1',1,1,999,'expense','shared','monthly',1)",
          );
          raw.execute(kEventsV7Sql);
          raw.execute(kPartnershipsV8Sql);
          raw.execute('PRAGMA user_version = 6');
        },
      ),
    );
    addTearDown(db.close);
    final RecurringRuleRow stored =
        (await db.select(db.recurringRules).get()).single;
    expect(stored.id, 'old');
    expect(stored.isSubscription, isFalse);
  });
}
