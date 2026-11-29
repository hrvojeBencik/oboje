import 'legacy_list_items.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime t = DateTime.utc(2026, 1, 1);

  PartnershipRow row({DateTime? plusUntil, String? plusSource}) =>
      PartnershipRow(
        id: 'p1',
        user1Id: 'u1',
        user2Id: 'u2',
        inviteCode: 'ABC123',
        inviteExpiresAt: t,
        status: PartnershipStatus.active,
        currency: 'EUR',
        plusUntil: plusUntil,
        plusSource: plusSource,
        createdAt: t,
        updatedAt: t,
      );

  test('plus_until and plus_source round-trip through remote JSON', () {
    final DateTime until = DateTime.utc(2027, 3, 12, 8, 30);
    final Map<String, Object?> json = row(
      plusUntil: until,
      plusSource: 'app_store',
    ).toRemoteJson();
    expect(json['plus_until'], '2027-03-12T08:30:00.000Z');
    expect(json['plus_source'], 'app_store');
    final PartnershipRow back = RemoteJson.toPartnershipRow(json);
    expect(back.plusUntil, until);
    expect(back.plusSource, 'app_store');
    expect(back.toRemoteJson(), json);
  });

  test('a remote row from before the columns existed has no Plus', () {
    final Map<String, Object?> json = row().toRemoteJson()
      ..remove('plus_until')
      ..remove('plus_source');
    final PartnershipRow back = RemoteJson.toPartnershipRow(json);
    expect(back.plusUntil, isNull);
    expect(back.plusSource, isNull);
  });

  test('plus is mirrored into Drift by applyRemote', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    final DateTime until = DateTime.utc(2027, 1, 1);
    await db.partnershipDao.applyRemote(
      row(plusUntil: until, plusSource: 'promo'),
    );
    final PartnershipRow stored =
        (await db.select(db.partnerships).get()).single;
    expect(stored.plusUntil!.isAtSameMomentAs(until), isTrue);
    expect(stored.plusSource, 'promo');
  });

  test('schema migration 5 -> 6 adds the plus columns', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE partnerships (
              id TEXT NOT NULL PRIMARY KEY,
              user1_id TEXT NOT NULL,
              user2_id TEXT NULL,
              invite_code TEXT NOT NULL,
              invite_expires_at INTEGER NOT NULL,
              status TEXT NOT NULL,
              currency TEXT NOT NULL,
              connected_at INTEGER NULL,
              archived_at INTEGER NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL
            )
          ''');
          raw.execute(
            'INSERT INTO partnerships (id, user1_id, user2_id, invite_code, '
            'invite_expires_at, status, currency, created_at, updated_at) '
            "VALUES ('old','a','b','X',1,'active','EUR',1,1)",
          );
          raw.execute(kEventsV7Sql);
          raw.execute(kRecurringRulesV6Sql);
          raw.execute('PRAGMA user_version = 5');
        },
      ),
    );
    addTearDown(db.close);
    final PartnershipRow stored =
        (await db.select(db.partnerships).get()).single;
    expect(stored.id, 'old');
    expect(stored.plusUntil, isNull);
    expect(stored.plusSource, isNull);
  });
}
