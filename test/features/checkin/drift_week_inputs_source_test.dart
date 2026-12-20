import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/data/repositories/drift_events_repository.dart';
import 'package:oboje_app/features/checkin/data/drift_week_inputs_source.dart';
import 'package:oboje_app/features/checkin/domain/week_summary.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';

void main() {
  // Sunday 2026-12-06: review week is Mon 2026-11-30 .. Sun 2026-12-06
  // (crosses November -> December boundary).
  final DateTime now = DateTime(2026, 12, 6, 19);
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftEventsRepository events;
  late DriftFinanceRepository finance;
  late DriftWeekInputsSource source;

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
        monthlyBudgetCents: 150000,
      );
    events = DriftEventsRepository(db, current, FixedClock(now));
    finance = DriftFinanceRepository(db, current, FixedClock(now));
    source = DriftWeekInputsSource(db, current, events, finance);
  });

  tearDown(() async => db.close());

  test(
    'loads live Drift data across month boundary and skips deleted lists/items',
    () async {
      await db.partnershipDao.upsertProfile(
        ProfilesCompanion.insert(
          userId: 'u1',
          displayName: 'Ana Novak',
          updatedAt: now,
        ),
      );
      await db.partnershipDao.upsertProfile(
        ProfilesCompanion.insert(
          userId: 'u2',
          displayName: 'Ivan Horvat',
          updatedAt: now,
        ),
      );

      await events.addEvent(
        title: 'Date night',
        startsAt: DateTime(2026, 12, 2, 20),
      );

      // Live list with one live item and one soft-deleted item.
      await db.listsDao.upsertList(
        ListsCompanion.insert(
          id: 'l1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          name: 'Groceries',
          type: ListType.simple,
          position: 0,
        ),
      );
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 2),
          listId: 'l1',
          itemText: 'Milk',
          isChecked: const Value(true),
          checkedAt: Value(DateTime(2026, 12, 2)),
          checkedBy: const Value('u1'),
          position: 0,
        ),
      );
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i2',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 2),
          deletedAt: Value(DateTime(2026, 12, 3)),
          listId: 'l1',
          itemText: 'Deleted item',
          position: 1,
        ),
      );

      // Soft-deleted list whose item itself isn't marked deleted must still be ignored.
      await db.listsDao.upsertList(
        ListsCompanion.insert(
          id: 'l-deleted',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          deletedAt: Value(now),
          name: 'Old list',
          type: ListType.complex,
          position: 1,
        ),
      );
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i3',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: DateTime(2026, 12, 1),
          updatedAt: DateTime(2026, 12, 1),
          listId: 'l-deleted',
          itemText: 'Orphaned item',
          position: 0,
        ),
      );

      final category = await finance.addCategory(
        name: 'Food',
        icon: '🍽️',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      final fund = await finance.createFund(
        name: 'Lisbon',
        icon: '✈️',
        targetAmount: 100000,
      );
      // Expense on Monday Nov 30 (in the review week, previous month).
      await finance.addTransaction(
        amount: 3000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 11, 30),
      );
      // Expense in December.
      await finance.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user2,
        occurredOn: DateTime(2026, 12, 4),
      );
      // Old November expense outside review week and outside December: filtered out.
      await finance.addTransaction(
        amount: 99999,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 11, 15),
      );
      // Fund deposit this week.
      await finance.addTransaction(
        amount: 10000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: DateTime(2026, 12, 5),
      );
      await finance.addRule(
        amount: 1299,
        type: TransactionType.expense,
        paidBy: Payer.shared,
        note: 'Streaming',
        frequency: Frequency.monthly,
        nextRunOn: DateTime(2026, 12, 10),
      );

      final WeekInputs inputs = await source.load(now);
      final WeekSummary summary = buildWeekSummary(inputs, now: now);

      expect(inputs.myName, 'Ana');
      expect(inputs.partnerName, 'Ivan');
      expect(inputs.monthlyLimit, 150000);
      expect(inputs.currency, 'EUR');
      expect(inputs.items.map((i) => i.text), ['Milk']);
      expect(summary.dateTitles, ['Date night']);
      expect(summary.tickedTotal, 1);
      expect(summary.tickedByMe, 1);
      expect(summary.money!.spent, 5000);
      expect(summary.money!.budget!.spent, 2000);
      expect(summary.goals.single.name, 'Lisbon');
      expect(summary.goals.single.delta, 10000);
      expect(summary.ahead.payments.single.label, 'Streaming');
    },
  );
}
