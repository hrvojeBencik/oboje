import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> enqueue(String rowId, {OutboxOp op = OutboxOp.upsert}) {
    return db.outboxDao.enqueue(
      tableName: 'lists',
      rowId: rowId,
      op: op,
      payload: {'id': rowId},
    );
  }

  group('OutboxDao', () {
    test('pending returns rows in seq order', () async {
      await enqueue('1');
      await enqueue('2');
      await enqueue('3');

      final pending = await db.outboxDao.pending();

      expect(pending.map((e) => e.rowId).toList(), ['1', '2', '3']);
      expect(
        pending.map((e) => e.seq).toList(),
        List<int>.from(pending.map((e) => e.seq))..sort(),
      );
    });

    test('markDone removes the row', () async {
      final seq = await enqueue('1');

      await db.outboxDao.markDone(seq);

      expect(await db.outboxDao.pending(), isEmpty);
    });

    test('markFailed increments attempts and stores the error', () async {
      final seq = await enqueue('1');

      await db.outboxDao.markFailed(seq, 'network error');
      await db.outboxDao.markFailed(seq, 'network error again');

      final row = (await db.outboxDao.pending()).single;

      expect(row.attempts, 2);
      expect(row.lastError, 'network error again');
    });

    test('markFailed called twice increments attempts to 2 and keeps the '
        'latest error', () async {
      final seq = await enqueue('1');

      await db.outboxDao.markFailed(seq, 'first failure');
      await db.outboxDao.markFailed(seq, 'second failure');

      final row = (await db.outboxDao.pending()).single;

      expect(row.attempts, 2);
      expect(row.lastError, 'second failure');
    });

    test(
      'watchPendingCount emits the count as rows are added and removed',
      () async {
        await enqueue('1');
        await enqueue('2');
        await enqueue('3');

        final expectation = expectLater(
          db.outboxDao.watchPendingCount(),
          emitsInOrder([3, 2]),
        );

        final first = (await db.outboxDao.pending()).first;
        await db.outboxDao.markDone(first.seq);

        await expectation;
      },
    );
  });
}
