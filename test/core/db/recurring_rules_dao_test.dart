import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 3, 15);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> addRule(
    String id, {
    required DateTime nextRunOn,
    bool isActive = true,
  }) {
    return db.recurringRulesDao.upsertRule(
      RecurringRulesCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: now,
        updatedAt: now,
        amount: 1000,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: nextRunOn,
        isActive: Value(isActive),
      ),
    );
  }

  group('RecurringRulesDao', () {
    test('due returns only active rules on or before today', () async {
      await addRule('overdue', nextRunOn: DateTime.utc(2026, 1, 1));
      await addRule('today', nextRunOn: now);
      await addRule('future', nextRunOn: DateTime.utc(2026, 4, 1));
      await addRule(
        'inactive',
        nextRunOn: DateTime.utc(2026, 1, 1),
        isActive: false,
      );

      final due = await db.recurringRulesDao.due('p1', now);

      expect(due.map((r) => r.id).toSet(), {'overdue', 'today'});
    });

    test('markRun advances nextRunOn and enqueues an outbox upsert', () async {
      await addRule('r1', nextRunOn: DateTime.utc(2026, 1, 1));

      await db.recurringRulesDao.markRun(
        'r1',
        DateTime.utc(2026, 2, 1),
        DateTime.utc(2026, 1, 1, 12),
      );

      final row = await db.recurringRulesDao.getRule('r1');
      expect(row?.nextRunOn.toUtc(), DateTime.utc(2026, 2, 1));
      final pending = await db.outboxDao.pending(limit: 10);
      // The initial upsertRule from addRule(), plus this markRun.
      expect(
        pending.where((r) => r.targetTable == 'recurring_rules'),
        hasLength(2),
      );
    });

    test('watchRules includes both active and inactive rules', () async {
      await addRule('active', nextRunOn: now);
      await addRule('inactive', nextRunOn: now, isActive: false);

      final rules = await db.recurringRulesDao.watchRules('p1').first;

      expect(rules.map((r) => r.id).toSet(), {'active', 'inactive'});
    });

    test('getRule returns null once soft-deleted', () async {
      await addRule('r1', nextRunOn: now);

      await db.recurringRulesDao.softDeleteRule('r1', now);

      expect(await db.recurringRulesDao.getRule('r1'), isNull);
    });
  });
}
