import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:oboje_app/features/receipts/data/repositories/drift_receipts_repository.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftFinanceRepository financeRepo;
  late DriftReceiptsRepository receiptsRepo;
  final DateTime now = DateTime(2026, 12, 11, 10, 0);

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
    financeRepo = DriftFinanceRepository(db, current, FixedClock(now));
    receiptsRepo = DriftReceiptsRepository(db, current);
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> insertCategory(String id, String name, {String p = 'p1'}) =>
      db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: id,
          partnershipId: p,
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          name: name,
          icon: 'tag',
          color: '#4463FF',
          kind: CategoryKind.expense,
        ),
      );

  Future<void> insertTx(
    String id, {
    String p = 'p1',
    TransactionType type = TransactionType.expense,
    String? categoryId,
    required DateTime occurredOn,
    String? note,
    DateTime? warrantyUntil,
  }) => db.financeDao.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      partnershipId: p,
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      amount: 12900,
      type: type,
      categoryId: Value(categoryId),
      paidBy: Payer.user1,
      occurredOn: occurredOn,
      note: Value(note),
      warrantyUntil: Value(warrantyUntil),
    ),
  );

  Future<void> insertPhoto(
    String id,
    String parentId, {
    String p = 'p1',
    AttachmentParent type = AttachmentParent.transaction,
    int position = 0,
  }) => db.attachmentsDao.insertLocal(
    AttachmentsCompanion.insert(
      id: id,
      partnershipId: p,
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      parentType: type,
      parentId: parentId,
      localPath: Value('/tmp/$id.jpg'),
      width: 100,
      height: 100,
      position: position,
    ),
  );

  group('DAO & ReceiptsRepository queries', () {
    test('joins transactions and categories, excludes deleted, list-item, '
        'settlement and other-partnership rows', () async {
      await insertCategory('c1', 'Electronics');
      await insertTx(
        'tx-old',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 11, 2),
        note: 'Router',
      );
      await insertTx(
        'tx-new',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 12, 5),
        note: 'TV',
      );
      await insertTx(
        'tx-deleted',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 12, 8),
      );
      await insertTx(
        'tx-settle',
        type: TransactionType.settlement,
        occurredOn: DateTime(2026, 12, 9),
      );
      await insertTx('tx-other', p: 'p2', occurredOn: DateTime(2026, 12, 10));

      await insertPhoto('a-old', 'tx-old');
      await insertPhoto('a-new-2', 'tx-new', position: 1);
      await insertPhoto('a-new-1', 'tx-new', position: 0);
      await insertPhoto('a-deleted-photo', 'tx-new', position: 2);
      await insertPhoto('a-of-deleted-tx', 'tx-deleted');
      await insertPhoto('a-settle', 'tx-settle');
      await insertPhoto('a-other', 'tx-other', p: 'p2');
      await insertPhoto('a-item', 'tx-new', type: AttachmentParent.listItem);

      await db.attachmentsDao.softDelete('a-deleted-photo', now);
      await db.financeDao.softDeleteTransaction('tx-deleted', now);

      final items = await receiptsRepo.watchReceiptPhotos().first;
      expect(items.map((e) => e.attachment.id), [
        'a-new-1',
        'a-new-2',
        'a-old',
      ]);
      expect(items.first.transaction.note, 'TV');
      expect(items.first.category?.name, 'Electronics');
    });

    test('watchWarranties returns only live expenses with warranty_until, '
        'soonest first', () async {
      await insertCategory('c1', 'Appliances');
      await insertTx(
        'tx-late',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 1, 1),
        warrantyUntil: DateTime(2029, 1, 1),
      );
      await insertTx(
        'tx-soon',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 6, 1),
        warrantyUntil: DateTime(2027, 2, 1),
      );
      await insertTx(
        'tx-no-warranty',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 6, 2),
      );
      await insertTx(
        'tx-deleted',
        categoryId: 'c1',
        occurredOn: DateTime(2026, 6, 3),
        warrantyUntil: DateTime(2026, 12, 20),
      );
      await insertTx(
        'tx-income',
        type: TransactionType.income,
        occurredOn: DateTime(2026, 6, 4),
        warrantyUntil: DateTime(2027, 1, 1),
      );
      await insertTx(
        'tx-other',
        p: 'p2',
        occurredOn: DateTime(2026, 6, 4),
        warrantyUntil: DateTime(2027, 1, 1),
      );
      await db.financeDao.softDeleteTransaction('tx-deleted', now);

      final warranties = await receiptsRepo.watchWarranties().first;
      expect(warranties.map((w) => w.transaction.id), ['tx-soon', 'tx-late']);
      expect(warranties.first.category?.name, 'Appliances');
    });
  });

  group('warranty_until add/update round-trip and outbox payload', () {
    test('add, update, and clear warranty_until persist date-only values '
        'and enqueue yyyy-MM-dd outbox payloads', () async {
      final created = await financeRepo.addTransaction(
        amount: 59900,
        type: TransactionType.expense,
        paidBy: Payer.user1,
        occurredOn: DateTime(2026, 12, 11, 14, 30),
        note: 'Espresso machine',
        warrantyUntil: DateTime(2028, 12, 11, 19, 15),
      );

      expect(created.warrantyUntil, DateTime(2028, 12, 11));
      var outbox = await db.outboxDao.pending();
      final Map<String, Object?> addPayload =
          jsonDecode(outbox.last.payload) as Map<String, Object?>;
      expect(addPayload['warranty_until'], '2028-12-11');

      await financeRepo.updateTransaction(
        created.id,
        warrantyUntil: DateTime(2029, 6, 30, 23, 59),
      );
      final updated = await receiptsRepo.getTransaction(created.id);
      expect(updated?.warrantyUntil, DateTime(2029, 6, 30));
      outbox = await db.outboxDao.pending();
      final Map<String, Object?> updatePayload =
          jsonDecode(outbox.last.payload) as Map<String, Object?>;
      expect(updatePayload['warranty_until'], '2029-06-30');

      await financeRepo.updateTransaction(created.id, clearWarranty: true);
      final cleared = await receiptsRepo.getTransaction(created.id);
      expect(cleared?.warrantyUntil, isNull);
      outbox = await db.outboxDao.pending();
      final Map<String, Object?> clearPayload =
          jsonDecode(outbox.last.payload) as Map<String, Object?>;
      expect(clearPayload['warranty_until'], isNull);
    });
  });

  group('getTransaction scoping', () {
    test(
      'returns only live, non-settlement rows of the current space',
      () async {
        await insertTx('mine', occurredOn: DateTime(2026, 12, 1));
        await insertTx('other', p: 'p2', occurredOn: DateTime(2026, 12, 1));
        await insertTx(
          'settle',
          type: TransactionType.settlement,
          occurredOn: DateTime(2026, 12, 1),
        );

        expect((await receiptsRepo.getTransaction('mine'))?.id, 'mine');
        expect(await receiptsRepo.getTransaction('other'), isNull);
        expect(await receiptsRepo.getTransaction('settle'), isNull);
        expect(await receiptsRepo.getTransaction('missing'), isNull);
      },
    );
  });
}
