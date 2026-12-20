import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/recap/data/drift_recap_repository.dart';
import 'package:oboje_app/features/recap/domain/month_recap.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftRecapRepository repo;

  setUp(() {
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: 'ana',
        currency: 'EUR',
        user1Id: 'me',
      );
    repo = DriftRecapRepository(db, current);
  });

  tearDown(() => db.close());

  test(
    'loads events, ticks, completed lists, spend, goals, thanks and names',
    () async {
      final DateTime nov10 = DateTime(2026, 11, 10, 12);
      final DateTime oct15 = DateTime(2026, 10, 15, 12);

      await db.partnershipDao.upsertProfile(
        ProfilesCompanion.insert(
          userId: 'me',
          displayName: 'Hrvoje Bencik',
          updatedAt: oct15,
        ),
      );
      await db.partnershipDao.upsertProfile(
        ProfilesCompanion.insert(
          userId: 'ana',
          displayName: 'Ana Horvat',
          updatedAt: oct15,
        ),
      );

      // Shared event + partner personal event (excluded) + my personal event.
      await db.eventsDao.upsertEvent(
        EventsCompanion.insert(
          id: 'e1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          title: 'Dinner',
          startsAt: nov10,
        ),
      );
      await db.eventsDao.upsertEvent(
        EventsCompanion.insert(
          id: 'e2',
          partnershipId: 'p1',
          createdBy: 'ana',
          createdAt: nov10,
          updatedAt: nov10,
          title: 'Ana dentist',
          startsAt: nov10,
          isPersonal: const Value(true),
        ),
      );

      // Completed list with 1 tick by me and 1 by Ana.
      await db.listsDao.upsertList(
        ListsCompanion.insert(
          id: 'l1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          name: 'Groceries',
          type: ListType.simple,
          position: 0,
        ),
      );
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          listId: 'l1',
          itemText: 'Milk',
          position: 0,
          isChecked: const Value(true),
          checkedAt: Value(nov10),
          checkedBy: const Value('me'),
        ),
      );
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i2',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          listId: 'l1',
          itemText: 'Bread',
          position: 1,
          isChecked: const Value(true),
          checkedAt: Value(nov10.add(const Duration(hours: 1))),
          checkedBy: const Value('ana'),
        ),
      );

      // Categories: normal + system (excluded).
      await db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: 'c1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: oct15,
          updatedAt: oct15,
          name: 'Food',
          icon: '🍽️',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        ),
      );
      await db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: 'cSys',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: oct15,
          updatedAt: oct15,
          name: 'Settle up',
          icon: 'wallet',
          color: '#000000',
          kind: CategoryKind.expense,
        ),
      );

      // Expenses: Oct 100€, Nov 80€ Food + Nov 50€ system (ignored).
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'txOct',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: oct15,
          updatedAt: oct15,
          amount: 10000,
          type: TransactionType.expense,
          categoryId: const Value('c1'),
          paidBy: Payer.user1,
          occurredOn: DateTime(2026, 10, 15),
        ),
      );
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'txNov',
          partnershipId: 'p1',
          createdBy: 'ana',
          createdAt: nov10,
          updatedAt: nov10,
          amount: 8000,
          type: TransactionType.expense,
          categoryId: const Value('c1'),
          paidBy: Payer.user2,
          occurredOn: DateTime(2026, 11, 10),
        ),
      );
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'txSys',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          amount: 5000,
          type: TransactionType.expense,
          categoryId: const Value('cSys'),
          paidBy: Payer.user1,
          occurredOn: DateTime(2026, 11, 11),
        ),
      );

      // Savings goal reached in Nov.
      await db.financeDao.upsertFund(
        FundsCompanion.insert(
          id: 'f1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: oct15,
          updatedAt: oct15,
          name: 'Trip',
          icon: '✈️',
          targetAmount: const Value(50000),
        ),
      );
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'depOct',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: oct15,
          updatedAt: oct15,
          amount: 30000,
          type: TransactionType.fundDeposit,
          fundId: const Value('f1'),
          paidBy: Payer.shared,
          occurredOn: DateTime(2026, 10, 20),
        ),
      );
      await db.financeDao.upsertTransaction(
        TransactionsCompanion.insert(
          id: 'depNov',
          partnershipId: 'p1',
          createdBy: 'ana',
          createdAt: nov10,
          updatedAt: nov10,
          amount: 20000,
          type: TransactionType.fundDeposit,
          fundId: const Value('f1'),
          paidBy: Payer.shared,
          occurredOn: DateTime(2026, 11, 12),
        ),
      );

      // Thank-yous in Nov.
      await db.thanksDao.applyRemoteThanks(
        ThanksRow(
          id: 'th1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: nov10,
          updatedAt: nov10,
          toUser: 'ana',
          targetKind: 'list_items',
          targetId: 'i2',
          targetLabel: 'Groceries',
        ),
      );
      await db.thanksDao.applyRemoteThanks(
        ThanksRow(
          id: 'th2',
          partnershipId: 'p1',
          createdBy: 'ana',
          createdAt: nov10,
          updatedAt: nov10,
          toUser: 'me',
          targetKind: 'event',
          targetId: 'e1',
          targetLabel: 'Dinner',
        ),
      );

      final MonthRecap recap = (await repo.load(DateTime(2026, 11)))!;
      expect(recap.solo, isFalse);
      expect(recap.myName, 'Hrvoje');
      expect(recap.partnerName, 'Ana');
      expect(recap.dates, 1);
      expect(recap.ticks!.total, 2);
      expect(recap.ticks!.mine, 1);
      expect(recap.ticks!.partner, 1);
      expect(recap.listsCompleted, 1);
      expect(recap.spend!.total, 8000);
      expect(recap.spend!.previousTotal, 10000);
      expect(recap.spend!.changePercent, -20);
      expect(recap.goal!.name, 'Trip');
      expect(recap.goal!.reachedThisMonth, isTrue);
      expect(recap.goal!.savedThisMonth, 20000);
      expect(recap.thanks!.fromMe, 1);
      expect(recap.thanks!.fromPartner, 1);
    },
  );
}
