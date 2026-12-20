import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/sync/remote_store.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/core/sync/sync_status.dart';
import 'package:oboje_app/core/util/clock.dart';

void main() {
  late AppDatabase db;
  late FakeRemoteStore remote;
  late SyncEngine engine;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
    remote = FakeRemoteStore();
    engine = SyncEngine(db, remote, FixedClock(now));
  });

  tearDown(() async {
    await engine.stop();
    await db.close();
  });

  Future<void> upsertList(String id, {DateTime? at, String name = 'name'}) {
    final ts = at ?? now;
    return db.listsDao.upsertList(
      ListsCompanion.insert(
        id: id,
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: ts,
        updatedAt: ts,
        name: name,
        type: ListType.simple,
        position: 0,
      ),
    );
  }

  Map<String, Object?> attachmentJson(
    String id, {
    required DateTime updatedAt,
    String storagePath = 'remote/a.jpg',
  }) {
    return {
      'id': id,
      'partnership_id': 'p1',
      'created_by': 'u1',
      'created_at': now.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': null,
      'parent_type': 'list_item',
      'parent_id': 'item1',
      'storage_path': storagePath,
      'width': 100,
      'height': 100,
      'position': 0,
    };
  }

  Map<String, Object?> listJson(
    String id, {
    required DateTime updatedAt,
    String name = 'remote',
  }) {
    return {
      'id': id,
      'partnership_id': 'p1',
      'created_by': 'u1',
      'created_at': now.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'deleted_at': null,
      'name': name,
      'icon': null,
      'type': 'simple',
      'position': 0,
    };
  }

  group('drain', () {
    test('sends outbox rows in seq order and empties the outbox; status '
        'goes pending then idle', () async {
      await upsertList('l1');
      await upsertList('l2');
      await upsertList('l3');

      final statuses = <SyncStatus>[];
      final sub = engine.status.listen(statuses.add);

      await engine.drain();
      await pumpEventQueue();
      await sub.cancel();

      expect(remote.calls, [
        'upsert:lists:l1',
        'upsert:lists:l2',
        'upsert:lists:l3',
      ]);
      expect(await db.outboxDao.pending(), isEmpty);
      // The subscription is made while the engine is still idle, so the
      // first event is that replayed current value, then the live pending
      // -> idle transition.
      expect(statuses, [SyncStatus.idle, SyncStatus.pending, SyncStatus.idle]);
    });

    test('a retryable failure sets that row aside but the rest of the '
        'round still runs; attempts and lastError are recorded; a later '
        'drain resumes the set-aside row', () async {
      await upsertList('l1');
      await engine.drain();
      remote.calls.clear();

      await upsertList('l2');
      await upsertList('l3');
      remote.failNextWith(Exception('network down'));

      await engine.drain();

      // l2 fails and is set aside, but l3 (after it in seq order) still
      // gets sent this same round — no head-of-line blocking.
      expect(remote.calls, ['upsert:lists:l2', 'upsert:lists:l3']);
      final pending = await db.outboxDao.pending();
      expect(pending.map((e) => e.rowId).toList(), ['l2']);
      expect(pending.first.attempts, 1);
      expect(pending.first.lastError, contains('network down'));

      // Backoff is testable without waiting real seconds: drain() returns
      // before the retry timer fires, and the chosen delay is exposed.
      expect(engine.retryScheduled, isTrue);
      expect(engine.lastScheduledRetryDelay, const Duration(seconds: 2));

      // failNextWith was single-use, so it is already "cleared"; a second
      // drain (as the real retry timer would eventually trigger) resumes
      // the row that was set aside.
      await engine.drain();

      expect(await db.outboxDao.pending(), isEmpty);
      expect(remote.calls, [
        'upsert:lists:l2',
        'upsert:lists:l3',
        'upsert:lists:l2',
      ]);
    });

    test('rejectNext drops that row and continues; status is error after '
        'the round and idle after the next fully successful drain', () async {
      await upsertList('l1');
      await upsertList('l2');
      remote.rejectNext('duplicate');

      final statuses = <SyncStatus>[];
      final sub = engine.status.listen(statuses.add);

      await engine.drain();
      await pumpEventQueue();

      expect(remote.calls, ['upsert:lists:l1', 'upsert:lists:l2']);
      expect(await db.outboxDao.pending(), isEmpty);
      expect(statuses.last, SyncStatus.error);

      await upsertList('l3');
      await engine.drain();
      await pumpEventQueue();
      await sub.cancel();

      expect(await db.outboxDao.pending(), isEmpty);
      expect(statuses.last, SyncStatus.idle);
    });

    test('a RemoteRejected row records lastRejectionMessage with the table '
        'and row id, cleared once a later drain fully succeeds', () async {
      await upsertList('l1');
      remote.rejectNext('duplicate');

      await engine.drain();

      expect(engine.lastRejectionMessage, contains('lists'));
      expect(engine.lastRejectionMessage, contains('l1'));

      await upsertList('l2');
      await engine.drain();

      expect(engine.lastRejectionMessage, isNull);
    });

    test('a row dropped for having failed too many times also records '
        'lastRejectionMessage with the table and row id', () async {
      await upsertList('l1');
      final seq = (await db.outboxDao.pending()).single.seq;
      for (var i = 0; i < 21; i++) {
        await db.outboxDao.markFailed(seq, 'still failing');
      }

      await engine.drain();

      expect(engine.lastRejectionMessage, contains('lists'));
      expect(engine.lastRejectionMessage, contains('l1'));
    });

    test('concurrent drain() calls do not double-send', () async {
      await upsertList('l1');
      await upsertList('l2');
      await upsertList('l3');

      await Future.wait([engine.drain(), engine.drain()]);

      expect(remote.calls, [
        'upsert:lists:l1',
        'upsert:lists:l2',
        'upsert:lists:l3',
      ]);
      expect(await db.outboxDao.pending(), isEmpty);
    });

    test('drains the full backlog across multiple 50-row batches in one '
        'call', () async {
      for (var i = 1; i <= 120; i++) {
        await upsertList('l$i');
      }

      await engine.drain();

      expect(remote.calls, [for (var i = 1; i <= 120; i++) 'upsert:lists:l$i']);
      expect(await db.outboxDao.pending(), isEmpty);
    });

    test('a retryable failure mid-backlog does not stop the round: every '
        'other row across every batch still gets sent, only the failed '
        'row stays pending', () async {
      for (var i = 1; i <= 120; i++) {
        await upsertList('l$i');
      }
      remote.failNextWith(Exception('network down'), afterSuccesses: 59);

      await engine.drain();

      // All 120 rows are attempted (the 60th throws but is still logged
      // as a call); only that one row is left behind.
      expect(remote.calls.length, 120);
      final pending = await db.outboxDao.pending(limit: 200);
      expect(pending.map((e) => e.rowId).toList(), ['l60']);
      expect(pending.single.attempts, 1);
      expect(pending.single.lastError, contains('network down'));
      expect(engine.retryScheduled, isTrue);
    });

    test('a delete op calls RemoteStore.delete with the deleted_at from the '
        'outbox payload', () async {
      await upsertList('l1');
      await engine.drain();
      remote.calls.clear();

      final deletedAt = now.add(const Duration(hours: 1));
      await db.listsDao.softDeleteList('l1', deletedAt);

      await engine.drain();

      expect(remote.calls, ['delete:lists:l1']);
      expect(await db.outboxDao.pending(), isEmpty);

      final remoteRows = await remote.pullSince('lists', 'p1', null);
      final remoteRow = remoteRows.singleWhere((c) => c.rowId == 'l1');
      expect(DateTime.parse(remoteRow.row['deleted_at']! as String), deletedAt);
    });

    test('a row for a table no longer in syncedTables (e.g. a stale '
        '"profiles" row from an older app version) is dropped without ever '
        'calling the remote', () async {
      await db.outboxDao.enqueue(
        tableName: 'profiles',
        rowId: 'u1',
        op: OutboxOp.upsert,
        payload: {'user_id': 'u1'},
      );

      await engine.drain();

      expect(remote.calls, isEmpty);
      expect(await db.outboxDao.pending(), isEmpty);
      expect(engine.currentStatus, SyncStatus.error);
    });

    test('a row that has failed more than 20 times is dropped without a '
        'further remote call', () async {
      await upsertList('l1');
      final seq = (await db.outboxDao.pending()).single.seq;
      for (var i = 0; i < 21; i++) {
        await db.outboxDao.markFailed(seq, 'still failing');
      }

      await engine.drain();

      expect(remote.calls, isEmpty);
      expect(await db.outboxDao.pending(), isEmpty);
      expect(engine.currentStatus, SyncStatus.error);
    });
  });

  group('status', () {
    test('currentStatus and a fresh subscription both reflect a prior '
        'rejection: the first event on the new stream is error', () async {
      await upsertList('l1');
      remote.rejectNext('duplicate');

      await engine.drain();
      await pumpEventQueue();

      expect(engine.currentStatus, SyncStatus.error);
      expect(await engine.status.first, SyncStatus.error);
    });

    test('two subscribers observe the same status sequence', () async {
      await upsertList('l1');

      final statusesA = <SyncStatus>[];
      final statusesB = <SyncStatus>[];
      final subA = engine.status.listen(statusesA.add);
      final subB = engine.status.listen(statusesB.add);

      await engine.drain();
      await pumpEventQueue();
      await subA.cancel();
      await subB.cancel();

      expect(statusesA, statusesB);
      expect(statusesA, [SyncStatus.idle, SyncStatus.pending, SyncStatus.idle]);
    });

    test('setting the same status twice in a row emits only once', () async {
      await upsertList('l1');
      final statuses = <SyncStatus>[];
      final sub = engine.status.listen(statuses.add);

      await engine.drain();
      await pumpEventQueue();
      expect(statuses, [SyncStatus.idle, SyncStatus.pending, SyncStatus.idle]);

      // The outbox is already empty, so this redundantly sets idle again;
      // it must not produce a second idle event.
      await engine.drain();
      await pumpEventQueue();

      expect(statuses, [SyncStatus.idle, SyncStatus.pending, SyncStatus.idle]);
      await sub.cancel();
    });
  });

  group('pullAll', () {
    test('records that the first pull is done, even when nothing came back, '
        'and clearing the partnership data forgets it', () async {
      expect(await db.syncStateDao.watchInitialPullDone('p1').first, isFalse);

      await engine.pullAll('p1');

      expect(await db.syncStateDao.watchInitialPullDone('p1').first, isTrue);
      expect(await db.syncStateDao.watchInitialPullDone('p2').first, isFalse);

      await db.clearPartnershipData();
      expect(await db.syncStateDao.watchInitialPullDone('p1').first, isFalse);
    });

    test('applies remote rows and stores lastPulledAt as the newest '
        'updatedAt; a later pullAll only picks up rows after it', () async {
      final t1 = now;
      remote.pushChange(
        RemoteChange(
          tableName: 'lists',
          rowId: 'l1',
          row: listJson('l1', updatedAt: t1, name: 'First'),
          updatedAt: t1,
        ),
      );

      await engine.pullAll('p1');

      final lists = await db.listsDao.watchLists('p1').first;
      expect(lists.single.name, 'First');
      expect((await db.syncStateDao.lastPulledAt('lists'))?.toUtc(), t1);
      // Nothing came back for other tables: their lastPulledAt is untouched.
      expect(await db.syncStateDao.lastPulledAt('events'), null);

      // A row exactly at the recorded `since` must not be re-applied...
      remote.pushChange(
        RemoteChange(
          tableName: 'lists',
          rowId: 'l2',
          row: listJson('l2', updatedAt: t1, name: 'AtBoundary'),
          updatedAt: t1,
        ),
      );
      // ...but one strictly after it must be.
      final t2 = t1.add(const Duration(minutes: 1));
      remote.pushChange(
        RemoteChange(
          tableName: 'lists',
          rowId: 'l3',
          row: listJson('l3', updatedAt: t2, name: 'Second'),
          updatedAt: t2,
        ),
      );

      await engine.pullAll('p1');

      final ids = (await db.listsDao.watchLists('p1').first).map((e) => e.id);
      expect(ids, containsAll(['l1', 'l3']));
      expect(ids, isNot(contains('l2')));
      expect((await db.syncStateDao.lastPulledAt('lists'))?.toUtc(), t2);
    });

    test('dispatches attachments to AttachmentsDao.applyRemote', () async {
      remote.pushChange(
        RemoteChange(
          tableName: 'attachments',
          rowId: 'a1',
          row: attachmentJson('a1', updatedAt: now),
          updatedAt: now,
        ),
      );

      await engine.pullAll('p1');

      final rows = await db.attachmentsDao
          .watchForParent(AttachmentParent.listItem, 'item1')
          .first;
      expect(rows, hasLength(1));
      expect(rows.single.storagePath, 'remote/a.jpg');
      expect(rows.single.localPath, isNull);
    });
  });

  group('live changes', () {
    test('a pushed change with a newer updatedAt overwrites a local row; an '
        'older one does not; neither enqueues an outbox row', () async {
      await upsertList('l1', name: 'Original');
      await engine.start('p1');

      final older = now.subtract(const Duration(days: 1));
      remote.pushChange(
        RemoteChange(
          tableName: 'lists',
          rowId: 'l1',
          row: listJson('l1', updatedAt: older, name: 'Stale'),
          updatedAt: older,
        ),
      );
      await pumpEventQueue();

      var current = await (db.select(
        db.lists,
      )..where((t) => t.id.equals('l1'))).getSingle();
      expect(current.name, 'Original');

      final newer = now.add(const Duration(days: 1));
      remote.pushChange(
        RemoteChange(
          tableName: 'lists',
          rowId: 'l1',
          row: listJson('l1', updatedAt: newer, name: 'Fresh'),
          updatedAt: newer,
        ),
      );
      await pumpEventQueue();

      current = await (db.select(
        db.lists,
      )..where((t) => t.id.equals('l1'))).getSingle();
      expect(current.name, 'Fresh');

      expect(await db.outboxDao.pending(), isEmpty);
    });
  });

  group('start', () {
    test(
      'is idempotent: a second call does not re-pull or re-subscribe',
      () async {
        await engine.start('p1');
        final callsAfterFirstStart = List<String>.of(remote.calls);

        await engine.start('p1');
        await pumpEventQueue();

        expect(remote.calls, callsAfterFirstStart);
      },
    );

    test('isStarted and activePartnershipId reflect start/stop', () async {
      expect(engine.isStarted, isFalse);
      expect(engine.activePartnershipId, isNull);

      await engine.start('p1');
      expect(engine.isStarted, isTrue);
      expect(engine.activePartnershipId, 'p1');

      await engine.stop();
      expect(engine.isStarted, isFalse);
      expect(engine.activePartnershipId, isNull);
    });
  });

  group('poll', () {
    test('while started, a periodic tick pulls the active partnership again '
        '(a safety net alongside the realtime channel — see '
        'RealtimeChannelManager)', () async {
      final pollEngine = SyncEngine(
        db,
        remote,
        FixedClock(now),
        pollInterval: const Duration(milliseconds: 10),
      );
      addTearDown(pollEngine.stop);

      await pollEngine.start('p1');
      remote.calls.clear();

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(remote.calls.where((c) => c.startsWith('pullSince:')), isNotEmpty);
    });

    test('stop cancels the poll timer: no further ticks afterwards', () async {
      final pollEngine = SyncEngine(
        db,
        remote,
        FixedClock(now),
        pollInterval: const Duration(milliseconds: 10),
      );

      await pollEngine.start('p1');
      await pollEngine.stop();
      remote.calls.clear();

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(remote.calls, isEmpty);
    });
  });
}
