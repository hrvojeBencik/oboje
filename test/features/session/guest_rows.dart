import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';

final DateTime guestT = DateTime.utc(2026, 12, 27, 10);

/// One row in every synced table of [space] (and a phone calendar link),
/// wired to each other, with the guest in every user column. The transaction
/// and the rule use the guest's Groceries category; an income category called
/// "Pets" is added.
Future<void> seedGuestRows(
  AppDatabase db,
  GuestSpace space, {
  bool deleted = false,
}) async {
  final String p = space.partnership.id;
  final String u = space.user.id;
  final DateTime? gone = deleted ? guestT : null;
  final String groceries = (await db.select(db.categories).get())
      .firstWhere((c) => c.name == 'Groceries')
      .id;

  await db
      .into(db.categories)
      .insertOnConflictUpdate(
        CategoryRow(
          id: 'pets',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          name: 'Pets',
          icon: 'heart',
          color: '#000000',
          kind: CategoryKind.expense,
          deletedAt: gone,
        ),
      );
  await db
      .into(db.lists)
      .insertOnConflictUpdate(
        ListRow(
          id: 'list',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          name: 'Shopping',
          type: ListType.simple,
          position: 0,
        ),
      );
  await db
      .into(db.listItems)
      .insertOnConflictUpdate(
        ListItemRow(
          id: 'item',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          listId: 'list',
          itemText: 'Milk',
          isChecked: true,
          checkedAt: guestT,
          checkedBy: u,
          position: 0,
          assignedTo: u,
          isPurchased: true,
          linkedTransactionId: 'tx',
        ),
      );
  for (final (String id, AttachmentParent type, String parent) in [
    ('att-item', AttachmentParent.listItem, 'item'),
    ('att-tx', AttachmentParent.transaction, 'tx'),
  ]) {
    await db
        .into(db.attachments)
        .insertOnConflictUpdate(
          AttachmentRow(
            id: id,
            partnershipId: p,
            createdBy: u,
            createdAt: guestT,
            updatedAt: guestT,
            deletedAt: gone,
            parentType: type,
            parentId: parent,
            localPath: '/photo.jpg',
            width: 1,
            height: 1,
            position: 0,
          ),
        );
  }
  await db
      .into(db.funds)
      .insertOnConflictUpdate(
        FundRow(
          id: 'fund',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          name: 'Trip',
          icon: 'plane',
          targetAmount: 1000,
        ),
      );
  await db
      .into(db.transactions)
      .insertOnConflictUpdate(
        TransactionRow(
          id: 'tx',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          amount: 500,
          type: TransactionType.expense,
          categoryId: groceries,
          paidBy: Payer.user1,
          occurredOn: DateTime.utc(2026, 12, 27, 12),
          sourceItemId: 'item',
          user1ShareBps: 7000,
        ),
      );
  await db
      .into(db.recurringRules)
      .insertOnConflictUpdate(
        RecurringRuleRow(
          id: 'rule',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          amount: 900,
          type: TransactionType.expense,
          categoryId: groceries,
          paidBy: Payer.user1,
          frequency: Frequency.monthly,
          nextRunOn: DateTime.utc(2027, 1, 1, 12),
          isActive: true,
          isSubscription: false,
        ),
      );
  await db
      .into(db.events)
      .insertOnConflictUpdate(
        EventRow(
          id: 'event',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          title: 'Dinner',
          startsAt: DateTime.utc(2027, 1, 2, 19),
          allDay: false,
          repeatRule: RepeatRule.never,
          isPinned: false,
          isPersonal: false,
        ),
      );
  await db
      .into(db.thanks)
      .insertOnConflictUpdate(
        ThanksRow(
          id: 'thanks',
          partnershipId: p,
          createdBy: u,
          createdAt: guestT,
          updatedAt: guestT,
          deletedAt: gone,
          toUser: u,
          targetKind: 'event',
          targetId: 'event',
        ),
      );
  await db
      .into(db.phoneCalendarLinks)
      .insertOnConflictUpdate(
        PhoneCalendarLinksCompanion.insert(
          eventId: 'event',
          partnershipId: p,
          calendarId: 'cal',
          deviceEventId: 'dev',
          obojeFp: 'a',
          deviceFp: 'b',
          syncedAt: guestT,
        ),
      );
}
