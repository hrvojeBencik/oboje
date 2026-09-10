import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  group('SyncStateDao', () {
    test('lastPulledAt returns null when no row exists', () async {
      expect(await db.syncStateDao.lastPulledAt('lists'), isNull);
    });

    test('setLastPulledAt then lastPulledAt returns the value', () async {
      final at = DateTime.utc(2026, 1, 1, 12, 30);

      await db.syncStateDao.setLastPulledAt('lists', at);

      final result = await db.syncStateDao.lastPulledAt('lists');
      expect(result?.toUtc(), at);
    });

    test('setting again overwrites the previous value', () async {
      final first = DateTime.utc(2026, 1, 1);
      final second = DateTime.utc(2026, 2, 1);

      await db.syncStateDao.setLastPulledAt('lists', first);
      await db.syncStateDao.setLastPulledAt('lists', second);

      final result = await db.syncStateDao.lastPulledAt('lists');
      expect(result?.toUtc(), second);
    });

    test('two different table names are tracked independently', () async {
      final listsAt = DateTime.utc(2026, 1, 1);
      final itemsAt = DateTime.utc(2026, 3, 1);

      await db.syncStateDao.setLastPulledAt('lists', listsAt);
      await db.syncStateDao.setLastPulledAt('list_items', itemsAt);

      expect((await db.syncStateDao.lastPulledAt('lists'))?.toUtc(), listsAt);
      expect(
        (await db.syncStateDao.lastPulledAt('list_items'))?.toUtc(),
        itemsAt,
      );
    });
  });
}
