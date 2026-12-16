import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/sqlite_errors.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';

/// Recurring materialization against a database running in a background
/// isolate, the way the app opens it (`driftDatabase`). There a SQLite
/// failure arrives as a `DriftRemoteException`, which the in-memory
/// database every other test uses never produces: the duplicate-occurrence
/// check only matched a bare `SqliteException`, so in the app it crashed
/// on every launch instead of skipping the occurrence (Sentry OBOJE-9).
void main() {
  late Directory dir;
  late AppDatabase db;
  late DriftFinanceRepository repository;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('oboje_isolate_db');
    db = AppDatabase(
      NativeDatabase.createInBackground(File('${dir.path}/app.sqlite')),
    );
    final current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    repository = DriftFinanceRepository(
      db,
      current,
      FixedClock(DateTime.utc(2026, 3, 15)),
    );
  });

  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  TransactionsCompanion occurrence(String id, String ruleId, DateTime on) {
    final now = DateTime.utc(2026, 3, 1);
    return TransactionsCompanion.insert(
      id: id,
      partnershipId: 'p1',
      createdBy: 'u1',
      createdAt: now,
      updatedAt: now,
      amount: 4500,
      type: TransactionType.expense,
      paidBy: Payer.shared,
      occurredOn: on,
      recurringRuleId: Value(ruleId),
    );
  }

  test('a duplicate occurrence surfaces as a remote exception whose cause '
      'is recognized as a unique violation', () async {
    await db
        .into(db.transactions)
        .insert(occurrence('a', 'r1', DateTime(2026, 2, 15)));
    Object? error;
    try {
      await db
          .into(db.transactions)
          .insert(occurrence('b', 'r1', DateTime(2026, 2, 15)));
    } catch (e) {
      error = e;
    }
    expect(error, isNotNull);
    expect(isUniqueViolation(error!), isTrue);
  });

  test('materializeDueRules skips an occurrence already stored under an '
      'older random id, and still moves the rule on', () async {
    final rule = await repository.addRule(
      amount: 4500,
      type: TransactionType.expense,
      paidBy: Payer.shared,
      frequency: Frequency.monthly,
      nextRunOn: DateTime(2026, 2, 15),
    );
    // What a 1.0 build left behind: the February occurrence under a
    // random id, while the rule still points at February.
    await db
        .into(db.transactions)
        .insert(occurrence('legacy-random-id', rule.id, DateTime(2026, 2, 15)));

    final inserted = await repository.materializeDueRules(
      DateTime(2026, 3, 15),
    );

    expect(inserted, 1, reason: 'only March is new');
    final rows = await db.select(db.transactions).get();
    expect(rows.map((r) => r.occurredOn).toSet(), {
      DateTime(2026, 2, 15),
      DateTime(2026, 3, 15),
    });
    final rules = await repository.watchRules().first;
    expect(rules.single.nextRunOn, DateTime(2026, 4, 15));
    expect(await repository.materializeDueRules(DateTime(2026, 3, 15)), 0);
  });

  test('a pulled occurrence replaces a local copy of the same occurrence '
      'under another id instead of failing the pull', () async {
    await db.financeDao.tryInsertMaterialized(
      occurrence('local-copy', 'r1', DateTime(2026, 2, 15)),
    );
    final remote = (await db.select(db.transactions).getSingle()).copyWith(
      id: 'server-id',
      amount: 5000,
      updatedAt: DateTime.utc(2026, 3, 2),
    );

    await db.financeDao.applyRemoteTransaction(remote);

    final rows = await db.select(db.transactions).get();
    expect(rows.map((r) => r.id), ['server-id']);
    expect(rows.single.amount, 5000);
    final pending = await db.outboxDao.pendingForRow(
      'transactions',
      'local-copy',
    );
    expect(pending, isEmpty, reason: 'the dropped copy is never pushed');
  });
}
