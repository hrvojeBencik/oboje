import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/db/remote_json.dart';
import 'package:twogether_app/core/sync/fake_remote_store.dart';
import 'package:twogether_app/core/sync/remote_store.dart';
import 'package:twogether_app/core/sync/sync_engine.dart';
import 'package:twogether_app/core/sync/sync_status.dart';
import 'package:twogether_app/core/util/clock.dart';

void main() {
  late AppDatabase db;
  late FakeRemoteStore remote;
  late SyncEngine engine;
  final t0 = DateTime.utc(2026, 1, 1, 10);

  setUp(() {
    db = AppDatabase.forTesting();
    remote = FakeRemoteStore();
    engine = SyncEngine(db, remote, FixedClock(t0));
  });

  tearDown(() async {
    await engine.stop();
    await db.close();
  });

  ListItemsCompanion item(
    String id, {
    required DateTime at,
    String? description,
    bool isChecked = false,
  }) {
    return ListItemsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: t0,
      updatedAt: at,
      listId: 'l1',
      itemText: 'Milk',
      position: 0,
      description: Value(description),
      isChecked: Value(isChecked),
    );
  }

  Future<Map<String, Object?>> remoteItem(String id) async {
    final changes = await remote.pullSince('list_items', 'p1', null);
    return changes.singleWhere((c) => c.rowId == id).row;
  }

  List<String> pushCalls() =>
      remote.calls.where((c) => !c.startsWith('pull')).toList();

  test('A edits the note offline, B checks the item: both survive', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();

    // A edits the note locally (offline): the outbox holds a patch only.
    final aEdit = t0.add(const Duration(minutes: 2));
    await db.listsDao.upsertItem(item('i1', at: aEdit, description: 'oat'));
    final queued = (await db.outboxDao.pending()).single;
    expect(queued.op, OutboxOp.update);
    expect(jsonDecode(queued.payload) as Map<String, Object?>, {
      'id': 'i1',
      'updated_at': aEdit.toIso8601String(),
      'description': 'oat',
    });

    // B checked the item meanwhile; the server row now has is_checked.
    final bAt = t0.add(const Duration(minutes: 1));
    final serverRow = {
      ...await remoteItem('i1'),
      'is_checked': true,
      'updated_at': bAt.toIso8601String(),
    };
    final change = RemoteChange(
      tableName: 'list_items',
      rowId: 'i1',
      row: serverRow,
      updatedAt: bAt,
    );
    remote.pushChange(change);

    // Incoming direction: B's change is older than A's local edit but is
    // still taken, and A's pending note stays.
    await engine.applyRemote(change);
    final local = (await db.listsDao.getItem('i1'))!;
    expect(local.isChecked, isTrue);
    expect(local.description, 'oat');

    // A's outbox drains: B's check is not overwritten.
    await engine.drain();
    final after = await remoteItem('i1');
    expect(after['is_checked'], isTrue);
    expect(after['description'], 'oat');
    expect(await db.outboxDao.pendingCount(), 0);
  });

  test('B check arriving while A edit is pending is not overwritten even '
      'when A drains first', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 2)), description: 'oat'),
    );
    // B's change lands on the server before A's patch is sent.
    remote.pushChange(
      RemoteChange(
        tableName: 'list_items',
        rowId: 'i1',
        row: {
          ...await remoteItem('i1'),
          'is_checked': true,
          'updated_at': t0.add(const Duration(minutes: 1)).toIso8601String(),
        },
        updatedAt: t0.add(const Duration(minutes: 1)),
      ),
    );

    await engine.drain();

    final after = await remoteItem('i1');
    expect(after['is_checked'], isTrue);
    expect(after['description'], 'oat');
  });

  Future<void> serverHasBChecked(DateTime at) async {
    remote.pushChange(
      RemoteChange(
        tableName: 'list_items',
        rowId: 'i1',
        row: {
          ...await remoteItem('i1'),
          'is_checked': true,
          'updated_at': at.toIso8601String(),
        },
        updatedAt: at,
      ),
    );
  }

  test('drain before any pull: the server response converges the local '
      'row', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 2)), description: 'oat'),
    );
    await serverHasBChecked(t0.add(const Duration(minutes: 1)));

    await engine.drain();

    final local = (await db.listsDao.getItem('i1'))!;
    expect(local.isChecked, isTrue);
    expect(local.description, 'oat');
    expect(await db.outboxDao.pendingCount(), 0);
  });

  test('a second pending edit survives the first response being '
      'applied', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 2)), description: 'oat'),
    );
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 3)), description: 'soy'),
    );
    await serverHasBChecked(t0.add(const Duration(minutes: 1)));
    // First patch pushed, second still pending when its response is applied.
    remote.failNextWith(Exception('offline'), afterSuccesses: 1);

    await engine.drain();

    final local = (await db.listsDao.getItem('i1'))!;
    expect(local.isChecked, isTrue);
    expect(local.description, 'soy');
    expect(await db.outboxDao.pendingCount(), 1);

    await engine.drain();
    expect((await remoteItem('i1'))['description'], 'soy');
    expect((await db.listsDao.getItem('i1'))!.description, 'soy');
    await engine.stop();
  });

  test(
    'without pending edits an older remote change is still ignored',
    () async {
      await db.listsDao.upsertItem(
        item('i1', at: t0.add(const Duration(hours: 1))),
      );
      await engine.drain();
      final stale = {
        ...await remoteItem('i1'),
        'is_checked': true,
        'updated_at': t0.toIso8601String(),
      };
      await engine.applyRemote(
        RemoteChange(
          tableName: 'list_items',
          rowId: 'i1',
          row: stale,
          updatedAt: t0,
        ),
      );
      expect((await db.listsDao.getItem('i1'))!.isChecked, isFalse);
    },
  );

  test('create then update both pending: sent in order, update as a '
      'patch', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 1)), description: 'oat'),
    );

    await engine.drain();

    expect(pushCalls(), ['upsert:list_items:i1', 'update:list_items:i1']);
    expect((await remoteItem('i1'))['description'], 'oat');
  });

  test('several pending updates for one row apply in order', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 1)), description: 'a'),
    );
    await db.listsDao.upsertItem(
      item(
        'i1',
        at: t0.add(const Duration(minutes: 2)),
        description: 'b',
        isChecked: true,
      ),
    );

    await engine.drain();

    final row = await remoteItem('i1');
    expect(row['description'], 'b');
    expect(row['is_checked'], isTrue);
  });

  test('a failed create defers the update behind it instead of sending it '
      'first', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await db.listsDao.upsertItem(
      item('i1', at: t0.add(const Duration(minutes: 1)), description: 'oat'),
    );
    remote.failNextWith(Exception('offline'));

    await engine.drain();

    expect(pushCalls(), ['upsert:list_items:i1']);
    final pending = await db.outboxDao.pending();
    expect(pending, hasLength(2));
    expect(pending.last.attempts, 0);

    await engine.drain();
    expect(await db.outboxDao.pendingCount(), 0);
    expect((await remoteItem('i1'))['description'], 'oat');
    await engine.stop();
  });

  test(
    'a legacy full-snapshot upsert for an existing row still drains',
    () async {
      await db.listsDao.upsertItem(item('i1', at: t0));
      await engine.drain();
      final row = (await db.listsDao.getItem('i1'))!;
      await db.outboxDao.enqueue(
        tableName: 'list_items',
        rowId: 'i1',
        op: OutboxOp.upsert,
        payload: row.toRemoteJson(),
      );

      await engine.drain();

      expect(pushCalls().last, 'upsert:list_items:i1');
      expect(await db.outboxDao.pendingCount(), 0);
    },
  );

  test('an update for a row missing remotely is dropped and does not block '
      'the queue', () async {
    await db.outboxDao.enqueue(
      tableName: 'list_items',
      rowId: 'ghost',
      op: OutboxOp.update,
      payload: {
        'id': 'ghost',
        'updated_at': t0.toIso8601String(),
        'description': 'x',
      },
    );
    await db.listsDao.upsertItem(item('i2', at: t0));

    await engine.drain();

    expect(await db.outboxDao.pendingCount(), 0);
    expect((await remoteItem('i2'))['id'], 'i2');
    expect(engine.lastRejectionMessage, contains('ghost'));
    expect(engine.currentStatus, SyncStatus.error);
  });

  test('soft delete still goes out as a delete', () async {
    await db.listsDao.upsertItem(item('i1', at: t0));
    await engine.drain();
    await db.listsDao.softDeleteItem('i1', t0.add(const Duration(minutes: 5)));
    await engine.drain();
    expect(pushCalls().last, 'delete:list_items:i1');
    expect((await remoteItem('i1'))['deleted_at'], isNotNull);
  });
}
