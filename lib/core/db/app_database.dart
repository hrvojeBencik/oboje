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
import 'tables/phone_calendar_links.dart';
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
    PhoneCalendarLinks,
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
  int get schemaVersion => 12;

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
      if (from < 11) {
        // Store all-day event dates (starts_at, ends_at) and repeat_until at
        // 12:00 UTC of their calendar day so changing time zones never shifts
        // cached dates. Existing rows stored local midnight in the phone's
        // zone; convert them using the current local zone.
        final hasEvents = await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'events'",
        ).get();
        if (hasEvents.isNotEmpty) {
          final rows = await customSelect(
            'SELECT id, all_day, starts_at, ends_at, repeat_until FROM events '
            'WHERE all_day = 1 OR repeat_until IS NOT NULL',
          ).get();
          int toUtcNoonSec(int epochSec) {
            final DateTime local = DateTime.fromMillisecondsSinceEpoch(
              epochSec * 1000,
            );
            return DateTime.utc(
                  local.year,
                  local.month,
                  local.day,
                  12,
                ).millisecondsSinceEpoch ~/
                1000;
          }

          for (final row in rows) {
            final String id = row.read<String>('id');
            final bool isAllDay = row.read<int>('all_day') != 0;
            final int startsSec = row.read<int>('starts_at');
            final int? endsSec = row.readNullable<int>('ends_at');
            final int? untilSec = row.readNullable<int>('repeat_until');

            final int nextStarts = isAllDay
                ? toUtcNoonSec(startsSec)
                : startsSec;
            final int? nextEnds = isAllDay && endsSec != null
                ? toUtcNoonSec(endsSec)
                : endsSec;
            final int? nextUntil = untilSec != null
                ? toUtcNoonSec(untilSec)
                : null;

            await customUpdate(
              'UPDATE events SET starts_at = ?, ends_at = ?, repeat_until = ? '
              'WHERE id = ?',
              variables: [
                Variable<int>(nextStarts),
                Variable<int>(nextEnds),
                Variable<int>(nextUntil),
                Variable<String>(id),
              ],
              updates: {events},
            );
          }
        }
      }
      if (from < 12) {
        // Oboje Plus: category budgets, warranties and the phone calendar
        // sync's device-only links.
        // (Older migration tests build only some tables, so check first.)
        Future<bool> has(String table) async => (await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
          variables: <Variable<Object>>[Variable<String>(table)],
        ).get()).isNotEmpty;
        if (await has('categories')) {
          await m.addColumn(categories, categories.monthlyBudgetMinor);
        }
        if (await has('transactions')) {
          await m.addColumn(transactions, transactions.warrantyUntil);
        }
        await m.createTable(phoneCalendarLinks);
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
        phoneCalendarLinks,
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
