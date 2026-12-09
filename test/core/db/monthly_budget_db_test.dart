import 'legacy_list_items.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime t = DateTime.utc(2026, 1, 1);

  PartnershipRow row({int? monthlyBudgetCents, DateTime? updatedAt}) =>
      PartnershipRow(
        id: 'p1',
        user1Id: 'u1',
        user2Id: 'u2',
        inviteCode: 'ABC123',
        inviteExpiresAt: t,
        status: PartnershipStatus.active,
        currency: 'EUR',
        monthlyBudgetCents: monthlyBudgetCents,
        createdAt: t,
        updatedAt: updatedAt ?? t,
      );

  test('monthly_budget_cents round-trips through remote JSON', () {
    final Map<String, Object?> json = row(
      monthlyBudgetCents: 150000,
    ).toRemoteJson();
    expect(json['monthly_budget_cents'], 150000);
    final PartnershipRow back = RemoteJson.toPartnershipRow(json);
    expect(back.monthlyBudgetCents, 150000);
    expect(back.toRemoteJson(), json);
  });

  test('a remote row without monthly_budget_cents has null budget', () {
    final Map<String, Object?> json = row().toRemoteJson()
      ..remove('monthly_budget_cents');
    final PartnershipRow back = RemoteJson.toPartnershipRow(json);
    expect(back.monthlyBudgetCents, isNull);
  });

  test('monthly_budget_cents is mirrored and cleared by applyRemote', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.partnershipDao.applyRemote(row(monthlyBudgetCents: 120000));
    PartnershipRow stored = (await db.select(db.partnerships).get()).single;
    expect(stored.monthlyBudgetCents, 120000);

    await db.partnershipDao.applyRemote(
      row(
        monthlyBudgetCents: null,
        updatedAt: t.add(const Duration(minutes: 1)),
      ),
    );
    stored = (await db.select(db.partnerships).get()).single;
    expect(stored.monthlyBudgetCents, isNull);
  });

  test('schema migration 8 -> 9 adds partnerships.monthly_budget_cents, '
      'keeps rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(kPartnershipsV8Sql);
          raw.execute(
            'INSERT INTO partnerships (id, user1_id, user2_id, invite_code, '
            'invite_expires_at, status, currency, created_at, updated_at) '
            "VALUES ('old','a','b','X',1,'active','EUR',1,1)",
          );
          raw.execute('PRAGMA user_version = 8');
        },
      ),
    );
    addTearDown(db.close);
    final PartnershipRow stored =
        (await db.select(db.partnerships).get()).single;
    expect(stored.id, 'old');
    expect(stored.monthlyBudgetCents, isNull);
  });
}
