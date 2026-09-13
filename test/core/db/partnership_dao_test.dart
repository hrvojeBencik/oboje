import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 1, 1);

  setUp(() {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    await db.close();
  });

  group('PartnershipDao.applyRemoteProfile', () {
    test(
      'inserts and then updates a row and leaves the outbox empty',
      () async {
        await db.partnershipDao.applyRemoteProfile(
          ProfileRow(
            userId: 'u1',
            displayName: 'Alex',
            avatarUrl: null,
            currentPartnershipId: null,
            updatedAt: now,
          ),
        );

        var row = await db.partnershipDao.getProfile('u1');
        expect(row != null, true);
        expect(row!.displayName, 'Alex');

        await db.partnershipDao.applyRemoteProfile(
          ProfileRow(
            userId: 'u1',
            displayName: 'Alexandra',
            avatarUrl: 'https://example.com/a.png',
            currentPartnershipId: 'p1',
            updatedAt: now,
          ),
        );

        row = await db.partnershipDao.getProfile('u1');
        expect(row!.displayName, 'Alexandra');
        expect(row.avatarUrl, 'https://example.com/a.png');
        expect(row.currentPartnershipId, 'p1');

        expect(await db.outboxDao.pending(), isEmpty);
      },
    );
  });

  group('PartnershipDao.hasArchivedForUser', () {
    Future<void> insertPartnership(
      String id,
      String user1Id,
      String? user2Id,
      PartnershipStatus status,
    ) => db.partnershipDao.upsert(
      PartnershipsCompanion.insert(
        id: id,
        user1Id: user1Id,
        user2Id: Value(user2Id),
        inviteCode: 'ABC123',
        inviteExpiresAt: now,
        status: status,
        currency: 'EUR',
        createdAt: now,
        updatedAt: now,
      ),
    );

    test('false when the user has no partnership at all', () async {
      expect(await db.partnershipDao.hasArchivedForUser('u1'), isFalse);
    });

    test('false when the user only has an active partnership', () async {
      await insertPartnership('p1', 'u1', 'u2', PartnershipStatus.active);

      expect(await db.partnershipDao.hasArchivedForUser('u1'), isFalse);
    });

    test('true when the user has an archived partnership, as either user1 or '
        'user2', () async {
      await insertPartnership('p1', 'u1', 'u2', PartnershipStatus.archived);
      expect(await db.partnershipDao.hasArchivedForUser('u1'), isTrue);
      expect(await db.partnershipDao.hasArchivedForUser('u2'), isTrue);
      expect(await db.partnershipDao.hasArchivedForUser('u3'), isFalse);
    });
  });

  group('PartnershipDao.upsertProfile', () {
    test('leaves one outbox row', () async {
      await db.partnershipDao.upsertProfile(
        ProfilesCompanion(
          userId: const Value<String>('u1'),
          displayName: const Value<String>('Alex'),
          updatedAt: Value<DateTime>(now),
        ),
      );

      final row = await db.partnershipDao.getProfile('u1');
      expect(row != null, true);
      expect(row!.displayName, 'Alex');

      final pending = await db.outboxDao.pending();
      expect(pending, hasLength(1));
      expect(pending.single.targetTable, 'profiles');
      expect(pending.single.rowId, 'u1');
      expect(pending.single.op, OutboxOp.upsert);
    });
  });
}
