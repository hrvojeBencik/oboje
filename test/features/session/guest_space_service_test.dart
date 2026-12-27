import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/sync/remote_store.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/onboarding/domain/first_run_gate.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/session/data/guest_space_service.dart';

import 'guest_rows.dart';

void main() {
  late AppDatabase db;
  late FakeRemoteStore remote;
  late MemoryHintStore hints;
  late GuestSpaceService service;

  const AuthUser user = AuthUser(id: 'real', email: 'a@oboje.test');

  Partnership target({
    String user1 = 'real',
    String? user2,
    String currency = 'EUR',
  }) => Partnership(
    id: 'host',
    user1Id: user1,
    user2Id: user2,
    inviteCode: 'ABC234',
    inviteExpiresAt: DateTime.utc(2027),
    status: user2 == null
        ? PartnershipStatus.pending
        : PartnershipStatus.active,
    currency: currency,
  );

  void remoteCategory(
    String id,
    String name, {
    CategoryKind kind = CategoryKind.expense,
    String partnershipId = 'host',
  }) {
    final Map<String, Object?> row = CategoryRow(
      id: id,
      partnershipId: partnershipId,
      createdBy: 'real',
      createdAt: guestT,
      updatedAt: guestT,
      name: name,
      icon: 'cart',
      color: '#000000',
      kind: kind,
    ).toRemoteJson();
    remote.pushChange(
      RemoteChange(
        tableName: 'categories',
        rowId: id,
        row: row,
        updatedAt: guestT,
      ),
    );
  }

  setUp(() {
    db = AppDatabase.forTesting();
    remote = FakeRemoteStore();
    hints = MemoryHintStore();
    service = GuestSpaceService(db, remote, hints, FixedClock(guestT));
  });

  tearDown(() => db.close());

  Future<GuestSpace> start() async {
    await service.start(currency: 'EUR');
    return (await service.current())!;
  }

  group('start', () {
    test('writes markers, profile, solo space and default categories, with '
        'nothing to push', () async {
      expect(await service.current(), isNull);
      final GuestSpace space = await start();

      expect(space.user.isGuest, isTrue);
      expect(space.partnership.isSolo, isTrue);
      expect(space.partnership.currency, 'EUR');
      expect(space.partnership.user1Id, space.user.id);
      expect(await db.syncStateDao.guestUserId(), space.user.id);
      expect(await db.syncStateDao.ownerUserId(), space.user.id);
      expect(await db.syncStateDao.syncedPartnershipId(), space.partnership.id);
      expect(
        await db.syncStateDao
            .watchInitialPullDone(space.partnership.id)
            .take(1)
            .single,
        isTrue,
      );
      final List<CategoryRow> categories = await db.select(db.categories).get();
      expect(
        categories.map((c) => '${c.name}/${c.icon}/${c.color}/${c.kind.name}'),
        <String>[
          'Groceries/cart/#4A6B5D/expense',
          'Home/home/#D89A88/expense',
          'Bills/receipt/#7A6F68/expense',
          'Fun/party/#9C5A46/expense',
          'Transport/car/#2C221E/expense',
          'Health/heart/#B5513F/expense',
          'Gifts/gift/#D89A88/expense',
          'Salary/wallet/#4A6B5D/income',
          'Other/plus/#7A6F68/income',
        ],
      );
      expect(
        (await db.partnershipDao.getProfile(space.user.id))!.displayName,
        '',
      );
      expect(await db.outboxDao.pendingCount(), 0);
    });

    test('a second start keeps the first space', () async {
      final GuestSpace first = await start();
      final GuestSpace second = await start();
      expect(second.user.id, first.user.id);
      expect(await db.select(db.categories).get(), hasLength(9));
    });
  });

  test('hasData and hasMoney: default categories and deleted rows do not '
      'count', () async {
    final GuestSpace space = await start();
    expect(await service.hasData(), isFalse);
    await seedGuestRows(db, space, deleted: true);
    expect(await service.hasData(), isFalse);
    expect(await service.hasMoney(), isFalse);
    // An upsert would keep the old `deleted_at`.
    await db.delete(db.lists).go();
    await db.delete(db.transactions).go();
    await seedGuestRows(db, space);
    expect(await service.hasData(), isTrue);
    expect(await service.hasMoney(), isTrue);
  });

  test('hasData: a renamed category counts', () async {
    await start();
    await (db.update(db.categories)..where((t) => t.name.equals('Fun'))).write(
      const CategoriesCompanion(name: Value('Hobbies')),
    );
    expect(await service.hasData(), isTrue);
    expect(await service.hasMoney(), isFalse);
  });

  test('deletePhotos removes the files, missing ones are no problem', () async {
    final GuestSpace space = await start();
    await seedGuestRows(db, space);
    final Directory dir = await Directory.systemTemp.createTemp('guest');
    addTearDown(() => dir.delete(recursive: true));
    final File photo = await File('${dir.path}/a.jpg').writeAsString('x');
    await (db.update(db.attachments)..where((t) => t.id.equals('att-tx')))
        .write(AttachmentsCompanion(localPath: Value(photo.path)));

    await service.deletePhotos();

    expect(photo.existsSync(), isFalse);
  });

  test('currency and budget change the partnership row only', () async {
    await start();
    await service.setCurrency('USD');
    await service.setMonthlyBudget(5000);
    final Partnership p = (await service.current())!.partnership;
    expect(p.currency, 'USD');
    expect(p.monthlyBudgetCents, 5000);
    await service.setMonthlyBudget(null);
    expect((await service.current())!.partnership.monthlyBudgetCents, isNull);
    expect(await db.outboxDao.pendingCount(), 0);
  });

  group('adopt', () {
    Future<Map<String, Map<String, Object?>>> outbox() async => {
      for (final OutboxRow row in await db.outboxDao.pending(limit: 100))
        '${row.targetTable}/${row.rowId}':
            jsonDecode(row.payload) as Map<String, Object?>,
    };

    test('handles every synced table', () {
      expect(service.adoptedTables, <String>[
        for (final String table in SyncEngine.syncedTables)
          if (table != 'partnerships') table,
      ]);
    });

    test(
      'rewrites the ids of every table and queues one upsert per row',
      () async {
        final GuestSpace space = await start();
        await seedGuestRows(db, space);
        // An edit the guest made, waiting in the outbox.
        await db.outboxDao.enqueue(
          tableName: 'lists',
          rowId: 'list',
          op: OutboxOp.update,
          payload: {'id': 'list'},
        );
        await db.syncStateDao.setLastPulledAt('lists', guestT);
        service = GuestSpaceService(
          db,
          remote,
          hints,
          FixedClock(DateTime.utc(2027, 5)),
        );

        expect(await service.adopt(user, target()), isTrue);

        final Map<String, Map<String, Object?>> rows = await outbox();
        expect(await db.outboxDao.pendingCount(), rows.length);
        expect(
          rows.keys.map((k) => k.split('/').first).toSet(),
          service.adoptedTables.toSet(),
        );
        for (final Map<String, Object?> row in rows.values) {
          expect(row['partnership_id'], 'host');
          expect(row.values, isNot(contains(space.user.id)));
          expect(row['created_by'], 'real');
          // Newer than the partner's last pull, or they never get it.
          expect(row['updated_at'], DateTime.utc(2027, 5).toIso8601String());
        }
        expect(rows['list_items/item']!['checked_by'], 'real');
        expect(rows['list_items/item']!['assigned_to'], 'real');
        expect(rows['list_items/item']!['linked_transaction_id'], 'tx');
        expect(rows['thanks/thanks']!['to_user'], 'real');
        expect(rows['transactions/tx']!['paid_by'], 'user1');
        expect(rows['transactions/tx']!['user1_share_bps'], 7000);
        expect(rows['attachments/att-tx'], isNot(contains('local_path')));

        expect((await db.select(db.lists).getSingle()).partnershipId, 'host');
        expect(
          (await db.select(db.attachments).get()).map((a) => a.localPath),
          everyElement('/photo.jpg'),
        );
        expect(
          (await db.select(db.phoneCalendarLinks).getSingle()).partnershipId,
          'host',
        );
        expect(await db.syncStateDao.guestUserId(), isNull);
        expect(await db.syncStateDao.ownerUserId(), 'real');
        expect(await db.syncStateDao.syncedPartnershipId(), 'host');
        expect(await db.syncStateDao.lastPulledAt('lists'), isNull);
        expect(await db.select(db.partnerships).get(), isEmpty);
        expect(await db.select(db.profiles).get(), isEmpty);
        expect(hints.seen, contains(FirstRunGate.keyFor('real')));
      },
    );

    test('mirrors the payer for user2', () async {
      final GuestSpace space = await start();
      await seedGuestRows(db, space);

      await service.adopt(user, target(user1: 'partner', user2: 'real'));

      final Map<String, Map<String, Object?>> rows = await outbox();
      expect(rows['transactions/tx']!['paid_by'], 'user2');
      expect(rows['transactions/tx']!['user1_share_bps'], 3000);
      expect(rows['recurring_rules/rule']!['paid_by'], 'user2');
    });

    test('matches categories by name and kind, moves the others', () async {
      final GuestSpace space = await start();
      await seedGuestRows(db, space);
      remoteCategory('host-groceries', 'groceries');
      remoteCategory('host-pets', 'PETS', kind: CategoryKind.income);

      await service.adopt(user, target());

      final Map<String, Map<String, Object?>> rows = await outbox();
      // The seeded rows point at the guest's Groceries.
      expect(rows['transactions/tx']!['category_id'], 'host-groceries');
      expect(rows['recurring_rules/rule']!['category_id'], 'host-groceries');
      final Iterable<Object?> names = rows.entries
          .where((e) => e.key.startsWith('categories/'))
          .map((e) => e.value['name']);
      expect(names, isNot(contains('Groceries')));
      // Same name, other kind: not a match.
      expect(names, contains('Pets'));
      expect(names, hasLength(9));
      final List<CategoryRow> local = await db.select(db.categories).get();
      expect(local.map((c) => c.partnershipId).toSet(), {'host'});
      expect(local.map((c) => c.id), contains('host-groceries'));
    });

    test('deleted rows are dropped, not sent', () async {
      final GuestSpace space = await start();
      await seedGuestRows(db, space, deleted: true);

      await service.adopt(user, target());

      expect(
        (await outbox()).keys.where((k) => !k.startsWith('categories/')),
        isEmpty,
      );
      expect(await db.select(db.lists).get(), isEmpty);
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(hints.seen, isEmpty);
    });

    test('money stays behind when the currencies differ', () async {
      final GuestSpace space = await start();
      await seedGuestRows(db, space);

      await service.adopt(user, target(currency: 'USD'));

      final Map<String, Map<String, Object?>> rows = await outbox();
      expect(rows.keys.where((k) => k.startsWith('transactions/')), isEmpty);
      expect(rows.keys.where((k) => k.startsWith('recurring_rules/')), isEmpty);
      expect(rows['list_items/item']!['linked_transaction_id'], isNull);
      expect(rows, isNot(contains('attachments/att-tx')));
      expect(rows, contains('attachments/att-item'));
      expect(rows, contains('funds/fund'));
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(await db.select(db.recurringRules).get(), isEmpty);
    });

    test('a failed category pull changes nothing', () async {
      final GuestSpace space = await start();
      await seedGuestRows(db, space);
      remote.pullError = Exception('offline');

      await expectLater(service.adopt(user, target()), throwsException);

      expect(await db.syncStateDao.guestUserId(), space.user.id);
      expect(
        (await db.select(db.lists).getSingle()).partnershipId,
        space.partnership.id,
      );
      expect(await db.outboxDao.pendingCount(), 0);
    });

    test('nothing changes when it is no longer wanted', () async {
      final GuestSpace space = await start();

      expect(
        await service.adopt(user, target(), stillWanted: () => false),
        isFalse,
      );
      expect(await db.syncStateDao.guestUserId(), space.user.id);
    });
  });

  test('discard removes the guest only', () async {
    final GuestSpace space = await start();
    await seedGuestRows(db, space);
    await db.outboxDao.enqueue(
      tableName: 'lists',
      rowId: 'list',
      op: OutboxOp.upsert,
      payload: {'id': 'list'},
    );
    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(userId: 'real', displayName: 'Mia', updatedAt: guestT),
    );
    await db.listsDao.applyRemoteList(
      ListRow(
        id: 'mine',
        partnershipId: 'host',
        createdBy: 'real',
        createdAt: guestT,
        updatedAt: guestT,
        name: 'Mine',
        type: ListType.simple,
        position: 0,
      ),
    );
    await db.syncStateDao.setOwnerUserId('real');

    expect(await service.discard(), isTrue);

    expect((await db.select(db.lists).get()).map((l) => l.id), ['mine']);
    expect((await db.select(db.profiles).get()).single.userId, 'real');
    expect(await db.select(db.categories).get(), isEmpty);
    expect(await db.select(db.transactions).get(), isEmpty);
    expect(await db.select(db.partnerships).get(), isEmpty);
    expect(await db.select(db.phoneCalendarLinks).get(), isEmpty);
    expect(await db.outboxDao.pendingCount(), 0);
    expect(await db.syncStateDao.guestUserId(), isNull);
    expect(await db.syncStateDao.syncedPartnershipId(), isNull);
    expect(await db.syncStateDao.ownerUserId(), 'real');
  });

  test(
    'a remote space with only categories and deleted rows is empty',
    () async {
      remoteCategory('c', 'Groceries');
      expect(await service.isRemoteSpaceEmpty('host'), isTrue);

      final Map<String, Object?> row = {
        'id': 'l',
        'partnership_id': 'host',
        'updated_at': guestT.toIso8601String(),
        'deleted_at': guestT.toIso8601String(),
      };
      await remote.upsert('lists', row);
      expect(await service.isRemoteSpaceEmpty('host'), isTrue);
      await remote.upsert('events', {...row, 'id': 'e', 'deleted_at': null});
      expect(await service.isRemoteSpaceEmpty('host'), isFalse);
    },
  );
}
