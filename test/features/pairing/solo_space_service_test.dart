import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/sync_engine.dart';
import 'package:oboje_app/features/pairing/data/solo_space_service.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';

class _MockSyncEngine extends Mock implements SyncEngine {}

void main() {
  late AppDatabase db;
  late _MockSyncEngine syncEngine;
  late CurrentPartnership current;
  late SoloSpaceService service;
  final DateTime t = DateTime.utc(2026, 11, 29);

  void inSpace({String? partnerId}) => current.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: partnerId,
    currency: 'EUR',
    user1Id: 'u1',
  );

  setUp(() {
    db = AppDatabase.forTesting();
    syncEngine = _MockSyncEngine();
    current = CurrentPartnership();
    service = SoloSpaceService(db, syncEngine, current);
    SoloSpaceService.flushRetryDelay = Duration.zero;
    when(() => syncEngine.drain()).thenAnswer((_) async {});
  });

  tearDown(() => db.close());

  group('hasData', () {
    test('false without a space and in a space with a partner', () async {
      expect(await service.hasData(), isFalse);

      inSpace(partnerId: 'u2');
      await db.listsDao.upsertList(_list('l1'));
      expect(await service.hasData(), isFalse);
    });

    test('false for an empty solo space', () async {
      inSpace();
      expect(await service.hasData(), isFalse);
    });

    test('true for a list', () async {
      inSpace();
      await db.listsDao.upsertList(_list('l1'));
      expect(await service.hasData(), isTrue);
    });

    test('true for an event', () async {
      inSpace();
      await db.eventsDao.upsertEvent(
        EventsCompanion.insert(
          id: 'e1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: t,
          updatedAt: t,
          title: 'Dinner',
          startsAt: t,
        ),
      );
      expect(await service.hasData(), isTrue);
    });

    test('anything deleted does not count', () async {
      inSpace();
      await db.listsDao.upsertList(_list('l1'));
      await db.listsDao.softDeleteList('l1', t);
      expect(await service.hasData(), isFalse);
    });

    test('another space\'s rows do not count', () async {
      inSpace();
      await db.listsDao.upsertList(_list('l1', partnershipId: 'other'));
      expect(await service.hasData(), isFalse);
    });
  });

  group('flush', () {
    test('returns once the outbox is empty', () async {
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: 'l1',
        op: OutboxOp.upsert,
        payload: const <String, Object?>{'id': 'l1'},
      );
      when(() => syncEngine.drain()).thenAnswer((_) async {
        await db.delete(db.outbox).go();
      });

      await service.flush();

      verify(() => syncEngine.drain()).called(1);
    });

    test('with nothing waiting it still drains once and passes', () async {
      await service.flush();
      verify(() => syncEngine.drain()).called(1);
    });

    test('gives up with sync_incomplete when changes stay behind', () async {
      await db.outboxDao.enqueue(
        tableName: 'lists',
        rowId: 'l1',
        op: OutboxOp.upsert,
        payload: const <String, Object?>{'id': 'l1'},
      );

      await expectLater(
        service.flush(),
        throwsA(
          isA<PairingFailure>().having(
            (PairingFailure f) => f.code,
            'code',
            'sync_incomplete',
          ),
        ),
      );
      verify(() => syncEngine.drain()).called(3);
    });

    test('a photo that has not been uploaded counts as unsent', () async {
      await db.attachmentsDao.insertLocal(
        AttachmentsCompanion.insert(
          id: 'a1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: t,
          updatedAt: t,
          parentType: AttachmentParent.listItem,
          parentId: 'i1',
          width: 10,
          height: 10,
          position: 0,
          localPath: const Value('/tmp/a1.jpg'),
        ),
      );
      await db.delete(db.outbox).go();

      await expectLater(service.flush(), throwsA(isA<PairingFailure>()));
    });
  });
}

ListsCompanion _list(String id, {String partnershipId = 'p1'}) =>
    ListsCompanion.insert(
      id: id,
      partnershipId: partnershipId,
      createdBy: 'u1',
      createdAt: DateTime.utc(2026, 11, 29),
      updatedAt: DateTime.utc(2026, 11, 29),
      name: 'Groceries',
      type: ListType.simple,
      position: 0,
    );
