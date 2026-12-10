import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'converters.dart';
import 'daos/attachments_dao.dart';
import 'daos/events_dao.dart';
import 'daos/finance_dao.dart';
import 'daos/lists_dao.dart';
import 'daos/outbox_dao.dart';
import 'daos/partnership_dao.dart';
import 'daos/recurring_rules_dao.dart';
import 'daos/sync_state_dao.dart';
import 'daos/thanks_dao.dart';
import 'tables/attachments.dart';
import 'tables/categories.dart';
import 'tables/events.dart';
import 'tables/funds.dart';
import 'tables/list_items.dart';
import 'tables/lists.dart';
import 'tables/outbox.dart';
import 'tables/partnerships.dart';
import 'tables/profiles.dart';
import 'tables/recurring_rules.dart';
import 'tables/sync_state.dart';
import 'tables/thanks.dart';
import 'tables/transactions.dart';

part 'app_database.g.dart';

/// The app's local-first Drift database. UI reads only from here; every
/// write also enqueues an [Outbox] row for the sync engine.
@DriftDatabase(
  tables: [
    Profiles,
    Partnerships,
    Lists,
    ListItems,
    Attachments,
    Categories,
    Funds,
    Transactions,
    RecurringRules,
    Events,
    Thanks,
    Outbox,
    SyncState,
  ],
  daos: [
    ListsDao,
    AttachmentsDao,
    FinanceDao,
    RecurringRulesDao,
    EventsDao,
    ThanksDao,
    PartnershipDao,
    OutboxDao,
    SyncStateDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// In-memory database for tests; nothing is persisted to disk.
  AppDatabase.forTesting() : super(NativeDatabase.memory());

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) => m.createAll(),
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        // Per-expense split, stored as user1's share in basis points.
        await m.addColumn(transactions, transactions.user1ShareBps);
      }
      if (from < 3) {
        // Optional per-list budget.
        await m.addColumn(lists, lists.budgetMinor);
      }
      if (from < 4) {
        // Repeating events (ends_at already existed).
        await m.addColumn(events, events.repeatRule);
        await m.addColumn(events, events.repeatUntil);
      }
      if (from < 5) {
        // Who ticked a list item.
        await m.addColumn(listItems, listItems.checkedBy);
      }
      if (from < 6) {
        // Oboje Plus entitlement, mirrored from the partnership.
        await m.addColumn(partnerships, partnerships.plusUntil);
        await m.addColumn(partnerships, partnerships.plusSource);
      }
      if (from < 7) {
        // Recurring expenses can be marked as subscriptions.
        await m.addColumn(recurringRules, recurringRules.isSubscription);
      }
      if (from < 8) {
        // Personal ("just me") calendar events.
        await m.addColumn(events, events.isPersonal);
      }
      if (from < 9) {
        // Optional couple-level monthly spending limit (in minor units).
        await m.addColumn(partnerships, partnerships.monthlyBudgetCents);
      }
      if (from < 10) {
        // One-tap thank-yous between partners.
        await m.createTable(thanks);
      }
    },
  );

  /// Deletes the rows that belong to one partnership (every synced table
  /// and the outbox) together with the pull timestamps, keeping the
  /// profile, the partnership rows and the owner record. Called when the
  /// user's partnership changes (joined someone else's space, left a
  /// partner), so nothing of the previous one is shown or pushed and the
  /// next pull starts from the beginning for the new one.
  Future<void> clearPartnershipData() {
    return transaction(() async {
      for (final TableInfo<Table, dynamic> table in <TableInfo<Table, dynamic>>[
        lists,
        listItems,
        attachments,
        categories,
        funds,
        transactions,
        recurringRules,
        events,
        thanks,
        outbox,
      ]) {
        await delete(table).go();
      }
      final String? owner = await syncStateDao.ownerUserId();
      await delete(syncState).go();
      if (owner != null) await syncStateDao.setOwnerUserId(owner);
    });
  }

  /// Deletes every row of every table, in one transaction. Called by
  /// `SessionCubit` right before it emits `signedOut`, so no data from the
  /// previous account lingers locally.
  Future<void> clearAll() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}
