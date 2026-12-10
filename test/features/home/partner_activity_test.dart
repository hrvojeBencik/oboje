import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/home/data/drift_partner_activity_repository.dart';
import 'package:oboje_app/features/home/domain/partner_activity.dart';
import 'package:oboje_app/features/home/domain/usecases/watch_partner_activity_use_case.dart';
import 'package:oboje_app/features/thanks/data/drift_thanks_repository.dart';
import 'package:oboje_app/features/thanks/domain/thanks_target.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late WatchPartnerActivityUseCase useCase;
  late DriftPartnerActivityRepository repo;
  final DateTime now = DateTime.utc(2026, 3, 20, 12);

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
    repo = DriftPartnerActivityRepository(
      db,
      current,
      DriftThanksRepository(db, current, FixedClock(now)),
    );
    useCase = WatchPartnerActivityUseCase(repo, FixedClock(now));
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> list(String id, String name, {DateTime? deletedAt}) =>
      db.listsDao.upsertList(
        ListsCompanion.insert(
          id: id,
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: now,
          updatedAt: now,
          name: name,
          type: ListType.simple,
          position: 0,
          deletedAt: Value(deletedAt),
        ),
      );

  Future<void> item(
    String id, {
    String listId = 'l1',
    String by = 'ana',
    required DateTime at,
    String text = 'Milk',
    DateTime? deletedAt,
  }) => db.listsDao.upsertItem(
    ListItemsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: by,
      createdAt: at,
      updatedAt: at,
      listId: listId,
      itemText: text,
      position: 0,
      deletedAt: Value(deletedAt),
    ),
  );

  Future<void> ticked(
    String id, {
    String listId = 'l1',
    String? by = 'ana',
    DateTime? at,
    bool checked = true,
    DateTime? deletedAt,
  }) => db.listsDao.upsertItem(
    ListItemsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'me',
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now,
      listId: listId,
      itemText: 'Milk',
      position: 0,
      isChecked: Value(checked),
      checkedAt: Value(at),
      checkedBy: Value(by),
      deletedAt: Value(deletedAt),
    ),
  );

  Future<void> expense(
    String id, {
    String by = 'ana',
    required DateTime at,
    TransactionType type = TransactionType.expense,
    String? ruleId,
    String? categoryId,
    DateTime? deletedAt,
  }) => db.financeDao.upsertTransaction(
    TransactionsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: by,
      createdAt: at,
      updatedAt: at,
      amount: 4280,
      type: type,
      paidBy: Payer.user2,
      occurredOn: at,
      categoryId: Value(categoryId),
      recurringRuleId: Value(ruleId),
      deletedAt: Value(deletedAt),
    ),
  );

  Future<void> event(
    String id, {
    String by = 'ana',
    required DateTime at,
    DateTime? deletedAt,
  }) => db.eventsDao.upsertEvent(
    EventsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: by,
      createdAt: at,
      updatedAt: at,
      title: 'Dinner with parents',
      startsAt: DateTime.utc(2026, 11, 21, 19),
      deletedAt: Value(deletedAt),
    ),
  );

  Future<List<PartnerActivity>> run() => useCase().first;

  DateTime ago(Duration d) => now.subtract(d);

  group('sources and filters', () {
    test('merges items, expenses and events newest first', () async {
      await list('l1', 'Groceries');
      await db.financeDao.upsertCategory(
        CategoriesCompanion.insert(
          id: 'c1',
          partnershipId: 'p1',
          createdBy: 'me',
          createdAt: now,
          updatedAt: now,
          name: 'Groceries',
          icon: 'x',
          color: '#000000',
          kind: CategoryKind.expense,
        ),
      );
      await item('i1', at: ago(const Duration(hours: 5)));
      await expense('t1', at: ago(const Duration(hours: 2)), categoryId: 'c1');
      await event('e1', at: ago(const Duration(hours: 1)));

      final List<PartnerActivity> rows = await run();

      expect(rows.map((r) => r.kind).toList(), [
        PartnerActivityKind.eventAdded,
        PartnerActivityKind.expenseLogged,
        PartnerActivityKind.itemsAdded,
      ]);
      expect(rows[1].amount, 4280);
      expect(rows[1].categoryName, 'Groceries');
      expect(rows[1].transaction?.id, 't1');
      expect(rows[2].listName, 'Groceries');
      expect(rows[2].itemText, 'Milk');
      expect(rows[2].targetId, 'l1');
    });

    test('excludes my own rows and a former partner\'s rows', () async {
      await list('l1', 'Groceries');
      await item('mine', by: 'me', at: ago(const Duration(hours: 1)));
      await item('old', by: 'ex', at: ago(const Duration(hours: 1)));
      await expense('tm', by: 'me', at: ago(const Duration(hours: 1)));
      await expense('tx', by: 'ex', at: ago(const Duration(hours: 1)));
      await event('em', by: 'me', at: ago(const Duration(hours: 1)));
      await event('ex', by: 'ex', at: ago(const Duration(hours: 1)));

      expect(await run(), isEmpty);
    });

    test('excludes soft-deleted rows, deleted lists, rule-made '
        'expenses and non-expense types', () async {
      await list('l1', 'Groceries');
      await list('l2', 'Gone', deletedAt: now);
      await item('i1', at: ago(const Duration(hours: 1)), deletedAt: now);
      await item('i2', listId: 'l2', at: ago(const Duration(hours: 1)));
      await expense('t1', at: ago(const Duration(hours: 1)), deletedAt: now);
      await expense('t2', at: ago(const Duration(hours: 1)), ruleId: 'r1');
      await expense(
        't3',
        at: ago(const Duration(hours: 1)),
        type: TransactionType.settlement,
      );
      await event('e1', at: ago(const Duration(hours: 1)), deletedAt: now);

      expect(await run(), isEmpty);
    });

    test('ignores rows older than the 14-day window', () async {
      await list('l1', 'Groceries');
      await item('old', at: ago(const Duration(days: 15)));
      await item('new', at: ago(const Duration(days: 13)));

      final rows = await run();
      expect(rows, hasLength(1));
      expect(rows.single.targetId, 'l1');
    });

    test('is empty when there is no partner', () async {
      current.clear();
      expect(await run(), isEmpty);
    });

    test('applies the limit in SQL', () async {
      await list('l1', 'Groceries');
      for (var i = 0; i < 5; i++) {
        await item('i$i', at: ago(Duration(hours: i + 1)));
      }
      final rows = await db.listsDao
          .watchItemsCreatedBy(
            'p1',
            'ana',
            ago(const Duration(days: 14)),
            limit: 3,
          )
          .first;
      expect(rows, hasLength(3));
      expect(rows.first.item.id, 'i0');
    });
  });

  group('check-offs', () {
    Future<List<PartnerActivity>> checked() =>
        repo.watchItemsChecked(ago(const Duration(days: 14)), limit: 50).first;

    test('only the partner ticks, in the window, on live rows', () async {
      await list('l1', 'Groceries');
      await list('l2', 'Gone', deletedAt: now);
      await ticked('a', at: ago(const Duration(hours: 1)));
      await ticked('mine', by: 'me', at: ago(const Duration(hours: 1)));
      await ticked('former', by: 'x', at: ago(const Duration(hours: 1)));
      await ticked('old', at: ago(const Duration(days: 20)));
      await ticked('del', at: ago(const Duration(hours: 1)), deletedAt: now);
      await ticked('gone', listId: 'l2', at: ago(const Duration(hours: 1)));
      final rows = await checked();
      expect(rows, hasLength(1));
      expect(rows.single.kind, PartnerActivityKind.itemsChecked);
      expect(rows.single.listName, 'Groceries');
      expect(rows.single.targetId, 'l1');
    });

    test('an item unchecked again no longer appears', () async {
      await list('l1', 'Groceries');
      await ticked('a', at: ago(const Duration(hours: 1)));
      expect(await checked(), hasLength(1));
      await ticked('a', by: null, checked: false);
      expect(await checked(), isEmpty);
    });

    test('bursts group per list and kind', () async {
      await list('l1', 'Groceries');
      for (var i = 0; i < 3; i++) {
        await ticked('t$i', at: ago(Duration(minutes: i)));
      }
      await item('added', at: ago(const Duration(minutes: 1)));
      final rows = await run();
      final c = rows.where((r) => r.kind == PartnerActivityKind.itemsChecked);
      expect(c.single.count, 3);
      expect(
        rows.where((r) => r.kind == PartnerActivityKind.itemsAdded),
        hasLength(1),
      );
    });
  });

  group('thank-yous', () {
    Future<void> thanksFrom(
      String id, {
      String by = 'ana',
      String to = 'me',
      String? label = 'Groceries',
      required DateTime at,
    }) => db.thanksDao.applyRemoteThanks(
      ThanksRow(
        id: id,
        partnershipId: 'p1',
        createdBy: by,
        createdAt: at,
        updatedAt: at,
        toUser: to,
        targetKind: 'list_items',
        targetId: 'x',
        targetLabel: label,
      ),
    );

    test('a thank-you from the partner shows up as an activity row', () async {
      await thanksFrom('t1', at: ago(const Duration(minutes: 30)));
      await thanksFrom(
        'mine',
        by: 'me',
        to: 'ana',
        at: ago(const Duration(minutes: 5)),
      );
      final rows = await run();
      expect(rows, hasLength(1));
      expect(rows.single.kind, PartnerActivityKind.thanked);
      expect(rows.single.thanksLabel, 'Groceries');
      expect(thanksTargetOf(rows.single), isNull);
    });

    test('rows already thanked for are marked, others are not', () async {
      await list('l1', 'Groceries');
      await ticked('i1', at: ago(const Duration(hours: 3)));
      await event('e1', at: ago(const Duration(hours: 1)));
      await event('e2', at: ago(const Duration(hours: 2)));
      final repo = DriftThanksRepository(db, current, FixedClock(now));
      await repo.thank(kind: ThanksKind.event, targetId: 'e1');
      await repo.thank(kind: ThanksKind.listItems, targetId: 'i1');
      final rows = await run();
      bool thanked(String id) =>
          rows.firstWhere((r) => r.targetId == id || r.itemId == id).thanked;
      expect(thanked('e1'), isTrue);
      expect(thanked('e2'), isFalse);
      expect(thanked('i1'), isTrue);
    });

    test('a ticked burst is thanked through its newest item', () async {
      await list('l1', 'Groceries');
      await ticked('old', at: ago(const Duration(minutes: 3)));
      await ticked('new', at: ago(const Duration(minutes: 1)));
      final rows = await run();
      final target = thanksTargetOf(rows.single)!;
      expect(rows.single.count, 2);
      expect(target.kind, ThanksKind.listItems);
      expect(target.id, 'new');
      expect(target.label, 'Groceries');
    });

    test('added items cannot be thanked, expenses use the category', () {
      expect(
        thanksTargetOf(
          PartnerActivity(
            kind: PartnerActivityKind.itemsAdded,
            targetId: 'l1',
            at: now,
          ),
        ),
        isNull,
      );
      final target = thanksTargetOf(
        PartnerActivity(
          kind: PartnerActivityKind.expenseLogged,
          targetId: 't1',
          at: now,
          categoryName: 'Food',
        ),
      )!;
      expect(
        (target.kind, target.id, target.label),
        (ThanksKind.transaction, 't1', 'Food'),
      );
    });
  });

  group('mergePartnerActivity', () {
    PartnerActivity added(String listId, DateTime at, [String text = 'x']) =>
        PartnerActivity(
          kind: PartnerActivityKind.itemsAdded,
          targetId: listId,
          at: at,
          listName: listId,
          itemText: text,
        );

    PartnerActivity event(String id, DateTime at) => PartnerActivity(
      kind: PartnerActivityKind.eventAdded,
      targetId: id,
      at: at,
      eventTitle: id,
    );

    test('collapses a burst into one row with the newest time', () {
      final rows = mergePartnerActivity([
        added('l1', ago(const Duration(minutes: 10))),
        added('l1', ago(const Duration(minutes: 12))),
        added('l1', ago(const Duration(minutes: 14))),
        added('l1', ago(const Duration(minutes: 16))),
      ]);
      expect(rows, hasLength(1));
      expect(rows.single.count, 4);
      expect(rows.single.at, ago(const Duration(minutes: 10)));
    });

    test('keeps a burst going while each gap is within 5 minutes', () {
      final rows = mergePartnerActivity([
        added('l1', ago(const Duration(minutes: 0))),
        added('l1', ago(const Duration(minutes: 4))),
        added('l1', ago(const Duration(minutes: 8))),
      ]);
      expect(rows.single.count, 3);
    });

    test('splits on a gap over 5 minutes and on different lists', () {
      final rows = mergePartnerActivity([
        added('l1', ago(const Duration(minutes: 0))),
        added('l2', ago(const Duration(minutes: 1))),
        added('l1', ago(const Duration(minutes: 20))),
      ]);
      expect(rows.map((r) => (r.targetId, r.count)).toList(), [
        ('l1', 1),
        ('l2', 1),
        ('l1', 1),
      ]);
    });

    test('groups across an interleaved other row, keeping order', () {
      final rows = mergePartnerActivity([
        added('l1', ago(const Duration(minutes: 0))),
        event('e1', ago(const Duration(minutes: 1))),
        added('l1', ago(const Duration(minutes: 2))),
      ]);
      expect(rows.map((r) => r.kind).toList(), [
        PartnerActivityKind.itemsAdded,
        PartnerActivityKind.eventAdded,
      ]);
      expect(rows.first.count, 2);
    });

    test('keeps at most 5 rows, newest first', () {
      final rows = mergePartnerActivity([
        for (var i = 0; i < 8; i++) event('e$i', ago(Duration(hours: i))),
      ]);
      expect(rows.map((r) => r.targetId).toList(), [
        'e0',
        'e1',
        'e2',
        'e3',
        'e4',
      ]);
    });
  });
}
