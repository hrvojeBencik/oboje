import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/usecases/set_category_budget_use_case.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftFinanceRepository repository;
  late SetCategoryBudgetUseCase useCase;
  late List<({String type, Map<String, Object?>? props, num? value})> events;

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    repository = DriftFinanceRepository(
      db,
      current,
      FixedClock(DateTime.utc(2026, 6, 15, 10)),
    );
    useCase = SetCategoryBudgetUseCase(repository);
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await db.close();
  });

  test('sets, changes, and clears a category budget with partial outbox '
      'updates and analytics events', () async {
    final Category cat = await repository.addCategory(
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    // Drain initial insert outbox entry so we only inspect budget updates.
    for (final OutboxRow row in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(row.seq);
    }

    // 1. Set initial budget.
    await useCase(cat.id, 30000);
    expect((await repository.getCategory(cat.id))?.monthlyBudgetMinor, 30000);

    final List<OutboxRow> setOutbox = await db.outboxDao.pending();
    expect(setOutbox, hasLength(1));
    expect(setOutbox.single.op, OutboxOp.update);
    final Map<String, dynamic> setPatch =
        jsonDecode(setOutbox.single.payload) as Map<String, dynamic>;
    expect(
      setPatch.keys.toSet(),
      equals(<String>{'id', 'updated_at', 'monthly_budget_minor'}),
    );
    expect(setPatch['monthly_budget_minor'], 30000);
    await db.outboxDao.markDone(setOutbox.single.seq);

    // 2. Change budget.
    await useCase(cat.id, 45000);
    expect((await repository.getCategory(cat.id))?.monthlyBudgetMinor, 45000);
    final List<OutboxRow> changeOutbox = await db.outboxDao.pending();
    expect(changeOutbox, hasLength(1));
    expect(changeOutbox.single.op, OutboxOp.update);
    final Map<String, dynamic> changePatch =
        jsonDecode(changeOutbox.single.payload) as Map<String, dynamic>;
    expect(changePatch['monthly_budget_minor'], 45000);
    await db.outboxDao.markDone(changeOutbox.single.seq);

    // 3. Clear budget.
    await useCase(cat.id, null);
    expect((await repository.getCategory(cat.id))?.monthlyBudgetMinor, isNull);
    final List<OutboxRow> clearOutbox = await db.outboxDao.pending();
    expect(clearOutbox, hasLength(1));
    expect(clearOutbox.single.op, OutboxOp.update);
    final Map<String, dynamic> clearPatch =
        jsonDecode(clearOutbox.single.payload) as Map<String, dynamic>;
    expect(clearPatch.containsKey('monthly_budget_minor'), isTrue);
    expect(clearPatch['monthly_budget_minor'], isNull);

    expect(
      events.map((e) => (e.type, e.props?['action'])).toList(),
      equals(<(String, Object?)>[
        (AnalyticsEvent.budgetCategorySet, 'set'),
        (AnalyticsEvent.budgetCategorySet, 'changed'),
        (AnalyticsEvent.budgetCategorySet, 'cleared'),
      ]),
    );
  });

  test('rejects zero or negative monthly budget', () async {
    final Category cat = await repository.addCategory(
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    expect(() => useCase(cat.id, 0), throwsArgumentError);
    expect(() => useCase(cat.id, -100), throwsArgumentError);
    expect(events, isEmpty);
  });

  test('only the budget column changes: name, icon and other categories '
      'stay untouched', () async {
    final Category a = await repository.addCategory(
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    final Category b = await repository.addCategory(
      name: 'Dining',
      icon: 'fork',
      color: '#112233',
      kind: CategoryKind.expense,
    );
    await useCase(a.id, 12345);
    final Category after = (await repository.getCategory(a.id))!;
    expect(after.name, 'Groceries');
    expect(after.icon, 'cart');
    expect(after.color, '#4A6B5D');
    expect(after.monthlyBudgetMinor, 12345);
    expect((await repository.getCategory(b.id))!.monthlyBudgetMinor, isNull);
  });

  test('setting the same amount again is a change, clearing twice is cleared '
      'both times', () async {
    final Category cat = await repository.addCategory(
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    await useCase(cat.id, 100);
    await useCase(cat.id, 100);
    await useCase(cat.id, null);
    await useCase(cat.id, null);
    expect(events.map((e) => e.props?['action']).toList(), <Object?>[
      'set',
      'changed',
      'cleared',
      'cleared',
    ]);
  });

  test(
    'the event carries only the action, never the category or amount',
    () async {
      final Category cat = await repository.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await useCase(cat.id, 30000);
      expect(events.single.props, <String, Object?>{'action': 'set'});
      expect(events.single.value, isNull);
    },
  );

  test('an unknown category fails and tracks nothing', () async {
    await expectLater(useCase('missing', 100), throwsA(anything));
    expect(events, isEmpty);
  });
}
