import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/db/remote_json.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/finance/data/repositories/drift_finance_repository.dart';

void main() {
  late AppDatabase db;
  late DriftFinanceRepository repository;
  final DateTime now = DateTime.utc(2026, 3, 15);

  setUp(() {
    db = AppDatabase.forTesting();
    repository = DriftFinanceRepository(
      db,
      CurrentPartnership()..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      ),
      FixedClock(now),
    );
  });

  tearDown(() => db.close());

  Future<void> drainOutbox() async {
    for (final OutboxRow r in await db.outboxDao.pending()) {
      await db.outboxDao.markDone(r.seq);
    }
  }

  test('goal fields and emoji round-trip through remote JSON', () async {
    final fund = await repository.createFund(
      name: 'Lisbon',
      icon: '✈️',
      targetAmount: 300000,
      deadline: DateTime(2027, 6, 1),
    );
    final FundRow row = (await db.financeDao.getFund(fund.id))!;
    final Map<String, Object?> json = row.toRemoteJson();
    expect(json['icon'], '✈️');
    expect(json['target_amount'], 300000);
    expect(json['deadline'], '2027-06-01');

    final FundRow back = RemoteJson.toFundRow(json);
    expect(back.icon, '✈️');
    expect(back.targetAmount, 300000);
    expect(back.deadline, DateTime(2027, 6, 1));
  });

  test('a fund without a goal round-trips with null goal fields', () async {
    final fund = await repository.createFund(name: 'Pot', icon: '🐷');
    final Map<String, Object?> json = (await db.financeDao.getFund(fund.id))!
        .toRemoteJson();
    expect(json['target_amount'], isNull);
    expect(json['deadline'], isNull);
    final FundRow back = RemoteJson.toFundRow(json);
    expect(back.targetAmount, isNull);
    expect(back.deadline, isNull);
  });

  test('adding a goal sends only the goal columns', () async {
    final fund = await repository.createFund(name: 'Pot', icon: '🐷');
    await drainOutbox();

    await repository.updateFund(
      fund.id,
      targetAmount: 120000,
      deadline: DateTime(2027, 1, 31),
    );
    final OutboxRow queued = (await db.outboxDao.pending()).single;
    expect(queued.op, OutboxOp.update);
    final Map<String, dynamic> payload =
        jsonDecode(queued.payload) as Map<String, dynamic>;
    expect(payload.keys.toSet(), {
      'id',
      'updated_at',
      'target_amount',
      'deadline',
    });
    expect(payload['target_amount'], 120000);
    expect(payload['deadline'], '2027-01-31');
  });

  test('changing only the emoji sends only the icon', () async {
    final fund = await repository.createFund(
      name: 'Pot',
      icon: '🐷',
      targetAmount: 5000,
    );
    await drainOutbox();

    await repository.updateFund(fund.id, icon: '🏠');
    final OutboxRow queued = (await db.outboxDao.pending()).single;
    expect((jsonDecode(queued.payload) as Map<String, dynamic>).keys.toSet(), {
      'id',
      'updated_at',
      'icon',
    });
  });

  test('removing the goal clears both columns', () async {
    final fund = await repository.createFund(
      name: 'Pot',
      icon: '🐷',
      targetAmount: 5000,
      deadline: DateTime(2027, 1, 31),
    );
    await drainOutbox();

    await repository.updateFund(
      fund.id,
      clearTargetAmount: true,
      clearDeadline: true,
    );
    final Map<String, dynamic> payload = jsonDecode(
      (await db.outboxDao.pending()).single.payload,
    ) as Map<String, dynamic>;
    expect(payload['target_amount'], isNull);
    expect(payload.containsKey('target_amount'), isTrue);
    expect(payload.containsKey('deadline'), isTrue);
    expect((await db.financeDao.getFund(fund.id))!.targetAmount, isNull);
  });
}
