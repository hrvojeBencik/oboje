import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/remote_json.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/core/util/ids.dart';
import 'package:oboje_app/features/thanks/data/drift_thanks_repository.dart';
import 'package:oboje_app/features/thanks/domain/thanks_target.dart';

void main() {
  late AppDatabase db;
  late CurrentPartnership current;
  late DriftThanksRepository repo;
  final DateTime now = DateTime.utc(2026, 12, 12, 10);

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
    repo = DriftThanksRepository(db, current, FixedClock(now));
  });

  tearDown(() => db.close());

  test('thank stores a row to the partner and queues it for sync', () async {
    await repo.thank(
      kind: ThanksKind.listItems,
      targetId: 'i1',
      label: ' Groceries ',
    );
    final ThanksRow row = (await db.select(db.thanks).get()).single;
    expect(row.createdBy, 'me');
    expect(row.toUser, 'ana');
    expect(row.partnershipId, 'p1');
    expect(row.targetKind, 'list_items');
    expect(row.targetId, 'i1');
    expect(row.targetLabel, 'Groceries');

    final pending = await db.outboxDao.pendingForRow('thanks', row.id);
    expect(pending, hasLength(1));
    final Map<String, dynamic> payload =
        jsonDecode(pending.single.payload) as Map<String, dynamic>;
    expect(payload['to_user'], 'ana');
    expect(payload['target_kind'], 'list_items');
    expect(payload['created_by'], 'me');
  });

  test('one thank-you per target; another target is allowed', () async {
    await repo.thank(kind: ThanksKind.transaction, targetId: 't1');
    await repo.thank(kind: ThanksKind.transaction, targetId: 't1');
    await repo.thank(kind: ThanksKind.event, targetId: 't1');
    final rows = await db.select(db.thanks).get();
    expect(rows, hasLength(2));
    expect(rows.every((r) => r.targetLabel == null), isTrue);
  });

  test('the id is derived, so another device converges on one row', () async {
    await repo.thank(kind: ThanksKind.event, targetId: 'e1');
    expect(
      (await db.select(db.thanks).get()).single.id,
      deterministicId('me', 'event:e1'),
    );
  });

  test('without a partner (solo) nothing is written', () async {
    current.set(
      partnershipId: 'p1',
      userId: 'me',
      partnerId: null,
      currency: 'EUR',
    );
    await repo.thank(kind: ThanksKind.event, targetId: 'e1');
    expect(await db.select(db.thanks).get(), isEmpty);
    expect(await repo.watchSentKeys().first, isEmpty);
  });

  test('watchSentKeys lists my thank-yous, not the partner\'s', () async {
    await repo.thank(kind: ThanksKind.event, targetId: 'e1');
    await db.thanksDao.applyRemoteThanks(
      _row(id: 'x', createdBy: 'ana', toUser: 'me', targetId: 'e2'),
    );
    expect(await repo.watchSentKeys().first, {'event:e1'});
  });

  test(
    'tracks thanks.sent with target kind once per saved thank-you',
    () async {
      final List<AnalyticsRecord> records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
      addTearDown(() => Analytics.debugRecorder = null);

      await repo.thank(kind: ThanksKind.listItems, targetId: 'i1');
      await repo.thank(kind: ThanksKind.transaction, targetId: 't1');
      await repo.thank(
        kind: ThanksKind.transaction,
        targetId: 't1',
      ); // duplicate
      await repo.thank(kind: ThanksKind.event, targetId: 'e1');

      expect(records.map((AnalyticsRecord r) => r.type).toList(), <String>[
        AnalyticsEvent.thanksSent,
        AnalyticsEvent.thanksSent,
        AnalyticsEvent.thanksSent,
      ]);
      expect(
        records.map((AnalyticsRecord r) => r.props).toList(),
        <Map<String, Object?>?>[
          <String, Object?>{'target': 'listItems'},
          <String, Object?>{'target': 'transaction'},
          <String, Object?>{'target': 'event'},
        ],
      );

      // Solo user does not save or record.
      records.clear();
      current.set(
        partnershipId: 'p1',
        userId: 'me',
        partnerId: null,
        currency: 'EUR',
      );
      await repo.thank(kind: ThanksKind.event, targetId: 'e2');
      expect(records, isEmpty);
    },
  );

  group('remote json and sync', () {
    test('round-trips', () {
      final ThanksRow row = _row(label: 'Groceries');
      final Map<String, Object?> json = row.toRemoteJson();
      expect(json['to_user'], 'me');
      expect(json['target_label'], 'Groceries');
      expect(json['created_by'], 'ana');
      expect(RemoteJson.toThanksRow(json).toRemoteJson(), json);
    });

    test('applyRemoteThanks is last-write-wins and never enqueues', () async {
      await db.thanksDao.applyRemoteThanks(_row(label: 'New', at: now));
      await db.thanksDao.applyRemoteThanks(
        _row(label: 'Older', at: now.subtract(const Duration(hours: 1))),
      );
      expect((await db.select(db.thanks).get()).single.targetLabel, 'New');
      expect(await db.outboxDao.pendingForRow('thanks', 't1'), isEmpty);
    });

    test(
      'received thanks are watched newest first, own ones excluded',
      () async {
        await db.thanksDao.applyRemoteThanks(_row(id: 'a', at: now));
        await db.thanksDao.applyRemoteThanks(
          _row(id: 'b', at: now.add(const Duration(minutes: 1))),
        );
        await db.thanksDao.applyRemoteThanks(
          _row(id: 'c', createdBy: 'me', toUser: 'ana'),
        );
        final got = await db.thanksDao
            .watchReceived(
              'p1',
              'me',
              now.subtract(const Duration(days: 1)),
              limit: 5,
            )
            .first;
        expect(got.map((r) => r.id), ['b', 'a']);
      },
    );
  });

  test('schema migration 9 -> 10 creates the thanks table', () async {
    final AppDatabase old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(
            'CREATE TABLE partnerships (id TEXT NOT NULL PRIMARY KEY, '
            'user1_id TEXT NOT NULL, user2_id TEXT, invite_code TEXT NOT NULL, '
            'invite_expires_at INTEGER NOT NULL, status TEXT NOT NULL, '
            'currency TEXT NOT NULL, connected_at INTEGER, archived_at INTEGER, '
            'plus_until INTEGER, plus_source TEXT, monthly_budget_cents INTEGER, '
            'created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL)',
          );
          raw.execute('PRAGMA user_version = 9');
        },
      ),
    );
    addTearDown(old.close);
    expect(await old.select(old.thanks).get(), isEmpty);
  });
}

ThanksRow _row({
  String id = 't1',
  String createdBy = 'ana',
  String toUser = 'me',
  String targetId = 'i1',
  String? label,
  DateTime? at,
}) {
  final DateTime t = at ?? DateTime.utc(2026, 12, 12, 10);
  return ThanksRow(
    id: id,
    partnershipId: 'p1',
    createdBy: createdBy,
    createdAt: t,
    updatedAt: t,
    toUser: toUser,
    targetKind: 'list_items',
    targetId: targetId,
    targetLabel: label,
  );
}
