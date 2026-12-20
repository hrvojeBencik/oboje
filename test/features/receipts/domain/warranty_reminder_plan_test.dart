import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/receipts/domain/entities/receipt_entry.dart';
import 'package:oboje_app/features/receipts/domain/receipt_month_group.dart';
import 'package:oboje_app/features/receipts/domain/warranty_reminder_plan.dart';

void main() {
  group('warrantyReminderTime (30/7-day rule at 09:00 local)', () {
    test('schedules 30 days before at 09:00 when still in the future', () {
      final DateTime now = DateTime(2026, 12, 1, 8, 59);
      final DateTime end = DateTime(2026, 12, 31);
      expect(warrantyReminderTime(end, now), DateTime(2026, 12, 1, 9));
    });

    test(
      'falls back to 7 days before at 09:00 when 30 days before is past',
      () {
        final DateTime now = DateTime(2026, 12, 1, 9, 0);
        final DateTime end = DateTime(2026, 12, 31);
        expect(warrantyReminderTime(end, now), DateTime(2026, 12, 24, 9));
      },
    );

    test('schedules 7 days before when 10 days remain', () {
      final DateTime now = DateTime(2026, 12, 21, 10, 0);
      final DateTime end = DateTime(2026, 12, 31);
      expect(warrantyReminderTime(end, now), DateTime(2026, 12, 24, 9));
    });

    test('returns null when 7 days before is already past or equal to now', () {
      final DateTime end = DateTime(2026, 12, 31);
      expect(warrantyReminderTime(end, DateTime(2026, 12, 24, 9, 0)), isNull);
      expect(warrantyReminderTime(end, DateTime(2026, 12, 26, 12, 0)), isNull);
      expect(warrantyReminderTime(end, DateTime(2027, 1, 5, 12, 0)), isNull);
    });
  });

  group('planWarrantyReminders', () {
    test('keeps at most 16 soonest reminders sorted by fire time', () {
      final DateTime now = DateTime(2026, 12, 1, 8, 0);
      final List<WarrantyReminderCandidate> candidates =
          <WarrantyReminderCandidate>[
            // Past / too close -> dropped
            WarrantyReminderCandidate(
              transactionId: 'expired',
              title: 'Old',
              warrantyUntil: DateTime(2026, 11, 1),
            ),
            WarrantyReminderCandidate(
              transactionId: 'too-soon',
              title: 'Tomorrow',
              warrantyUntil: DateTime(2026, 12, 5),
            ),
            // 20 valid candidates in reverse chronological order
            for (int i = 20; i >= 1; i--)
              WarrantyReminderCandidate(
                transactionId: 'tx-$i',
                title: 'Item $i',
                warrantyUntil: DateTime(2027, 1, i),
              ),
          ];

      final List<PlannedWarrantyReminder> planned = planWarrantyReminders(
        candidates,
        now: now,
      );

      expect(planned, hasLength(16));
      expect(planned.first.transactionId, 'tx-1');
      expect(planned.last.transactionId, 'tx-16');
      for (int i = 1; i < planned.length; i++) {
        expect(planned[i].fireAt.isBefore(planned[i - 1].fireAt), isFalse);
      }
    });
  });

  group('receipt grouping, filtering, and warranty partitioning', () {
    const Category tech = Category(
      id: 'c-tech',
      name: 'Electronics',
      icon: 'devices',
      color: '#4463FF',
      kind: CategoryKind.expense,
    );
    const Category home = Category(
      id: 'c-home',
      name: 'Home',
      icon: 'home',
      color: '#3DD9A0',
      kind: CategoryKind.expense,
    );

    ReceiptEntry entry(
      String id, {
      required DateTime date,
      Category? category,
      String? note,
    }) => ReceiptEntry(
      attachment: Attachment(
        id: 'a-$id',
        parentType: AttachmentParent.transaction,
        parentId: id,
        width: 100,
        height: 100,
        position: 0,
      ),
      transaction: Transaction(
        id: id,
        amount: 5000,
        type: TransactionType.expense,
        categoryId: category?.id,
        paidBy: Payer.user1,
        occurredOn: date,
        note: note,
        createdBy: 'u1',
        updatedAt: date,
      ),
      category: category,
    );

    test(
      'groups by calendar month newest first and extracts filter choices',
      () {
        final List<ReceiptEntry> list = <ReceiptEntry>[
          entry(
            't1',
            date: DateTime(2026, 12, 10),
            category: tech,
            note: 'Laptop',
          ),
          entry(
            't2',
            date: DateTime(2026, 12, 2),
            category: home,
            note: 'Lamp',
          ),
          entry(
            't3',
            date: DateTime(2026, 11, 15),
            category: tech,
            note: 'Mouse',
          ),
        ];

        final List<ReceiptMonthGroup> groups = groupReceiptsByMonth(list);
        expect(groups.map((g) => g.month), [
          DateTime(2026, 12),
          DateTime(2026, 11),
        ]);
        expect(groups.first.entries.map((e) => e.transaction.id), ['t1', 't2']);
        expect(usedReceiptCategories(list).map((c) => c.id), [
          'c-tech',
          'c-home',
        ]);
        expect(availableReceiptMonths(list), [
          DateTime(2026, 12),
          DateTime(2026, 11),
        ]);

        expect(
          filterReceipts(
            list,
            categoryId: 'c-tech',
          ).map((e) => e.transaction.id),
          ['t1', 't3'],
        );
        expect(
          filterReceipts(
            list,
            month: DateTime(2026, 11, 20),
          ).map((e) => e.transaction.id),
          ['t3'],
        );
        expect(
          filterReceipts(list, query: 'lap').map((e) => e.transaction.id),
          ['t1'],
        );
        expect(
          filterReceipts(list, query: 'HOME').map((e) => e.transaction.id),
          ['t2'],
        );
        // accent-insensitive: "lapt" must still match; folded query on a
        // plain-ASCII note finds accented text and the other way round.
        expect(
          filterReceipts(<ReceiptEntry>[
            entry(
              'a1',
              date: DateTime(2026, 12, 1),
              category: tech,
              note: 'Café Čišćenje',
            ),
          ], query: 'cafe').map((e) => e.transaction.id),
          ['a1'],
        );
        expect(
          filterReceipts(<ReceiptEntry>[
            entry(
              'a1',
              date: DateTime(2026, 12, 1),
              category: tech,
              note: 'Café Čišćenje',
            ),
          ], query: 'ciscenje').map((e) => e.transaction.id),
          ['a1'],
        );
      },
    );

    test(
      'partitions active, expiring within 60 days, and expired warranties',
      () {
        final DateTime today = DateTime(2026, 12, 11);
        WarrantyEntry w(String id, DateTime until) => WarrantyEntry(
          transaction: Transaction(
            id: id,
            amount: 10000,
            type: TransactionType.expense,
            paidBy: Payer.user1,
            occurredOn: DateTime(2025, 1, 1),
            warrantyUntil: until,
            createdBy: 'u1',
            updatedAt: today,
          ),
        );

        final result = partitionWarranties([
          w('far', DateTime(2027, 6, 1)),
          w('soon2', DateTime(2027, 1, 15)),
          w('expiredOld', DateTime(2026, 5, 1)),
          w('today', DateTime(2026, 12, 11)),
          w('expiredRecent', DateTime(2026, 12, 10)),
        ], today);

        expect(result.active.map((e) => e.transaction.id), [
          'today',
          'soon2',
          'far',
        ]);
        expect(result.expiringSoon.map((e) => e.transaction.id), [
          'today',
          'soon2',
        ]);
        expect(result.expired.map((e) => e.transaction.id), [
          'expiredRecent',
          'expiredOld',
        ]);
      },
    );
  });
}
