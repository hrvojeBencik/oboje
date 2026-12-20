import 'legacy_list_items.dart';

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1);

  EventsCompanion event({bool? personal}) => EventsCompanion.insert(
    id: 'e1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: now,
    updatedAt: now,
    title: 'Run',
    startsAt: DateTime(2026, 3, 2, 18),
    isPersonal: personal == null ? const Value.absent() : Value(personal),
  );

  test('a new event is shared, not personal', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(event());
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    expect(row.isPersonal, isFalse);
    expect(row.toRemoteJson()['is_personal'], isFalse);
  });

  test('is_personal round-trips through remote JSON', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(event(personal: true));
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    final Map<String, Object?> json = row.toRemoteJson();
    expect(json['is_personal'], isTrue);
    final EventRow back = RemoteJson.toEventRow(json);
    expect(back.isPersonal, isTrue);
    expect(back.toRemoteJson(), json);

    // A row from a client that predates the column is shared.
    json.remove('is_personal');
    expect(RemoteJson.toEventRow(json).isPersonal, isFalse);
  });

  test('changing only the audience sends only that column', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(event());
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    await db.eventsDao.upsertEvent(
      row
          .copyWith(
            isPersonal: true,
            updatedAt: now.add(const Duration(minutes: 1)),
          )
          .toCompanion(false),
    );
    final pending = await db.outboxDao.pendingForRow('events', 'e1');
    final Map<String, dynamic> payload =
        jsonDecode(pending.last.payload) as Map<String, dynamic>;
    expect(payload['is_personal'], isTrue);
    expect(payload.containsKey('title'), isFalse);
  });

  test('schema migration 7 -> 8 adds events.is_personal, keeps rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute(kEventsV7Sql);
          raw.execute(
            'INSERT INTO events (id, partnership_id, created_by, created_at, '
            'updated_at, title, starts_at) VALUES '
            "('old','p','u',1,1,'Old',1000)",
          );
          raw.execute(kPartnershipsV8Sql);
          raw.execute('PRAGMA user_version = 7');
        },
      ),
    );
    addTearDown(db.close);

    final EventRow row = (await db.select(db.events).get()).single;
    expect(row.title, 'Old');
    expect(row.isPersonal, isFalse);
  });
}
