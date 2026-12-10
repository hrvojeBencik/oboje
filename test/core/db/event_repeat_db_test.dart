import 'legacy_list_items.dart';

import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/db/remote_json.dart';

void main() {
  final DateTime now = DateTime.utc(2026, 1, 1);

  EventsCompanion event({
    DateTime? endsAt,
    RepeatRule rule = RepeatRule.never,
    DateTime? until,
  }) => EventsCompanion.insert(
    id: 'e1',
    partnershipId: 'p1',
    createdBy: 'u1',
    createdAt: now,
    updatedAt: now,
    title: 'Gym',
    startsAt: DateTime(2026, 3, 2, 18),
    endsAt: Value(endsAt),
    repeatRule: Value(rule),
    repeatUntil: Value(until),
  );

  test('end and repeat fields round-trip through remote JSON', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(
      event(
        endsAt: DateTime(2026, 3, 2, 19, 30),
        rule: RepeatRule.everyTwoWeeks,
        until: DateTime(2026, 12, 31),
      ),
    );
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    final Map<String, Object?> json = row.toRemoteJson();
    expect(json['repeat_rule'], 'every_two_weeks');
    expect(json['repeat_until'], '2026-12-31');
    expect(json['ends_at'], isNotNull);
    final EventRow back = RemoteJson.toEventRow(json);
    expect(back.toRemoteJson(), json);
    expect(back.repeatRule, RepeatRule.everyTwoWeeks);
    expect(back.repeatUntil, DateTime(2026, 12, 31));

    // A row from an older client has neither field.
    json
      ..remove('repeat_rule')
      ..remove('repeat_until');
    final EventRow old = RemoteJson.toEventRow(json);
    expect(old.repeatRule, RepeatRule.never);
    expect(old.repeatUntil, isNull);
  });

  test('a new event defaults to never repeating', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(event());
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    expect(row.repeatRule, RepeatRule.never);
    expect(row.toRemoteJson()['repeat_until'], isNull);
  });

  test('editing only the repeat rule sends only that column', () async {
    final AppDatabase db = AppDatabase.forTesting();
    addTearDown(db.close);
    await db.eventsDao.upsertEvent(event());
    final EventRow row = (await db.eventsDao.getEvent('e1'))!;
    await db.eventsDao.upsertEvent(
      row
          .copyWith(
            repeatRule: RepeatRule.weekly,
            updatedAt: now.add(const Duration(minutes: 1)),
          )
          .toCompanion(false),
    );
    final pending = await db.outboxDao.pendingForRow('events', 'e1');
    final Map<String, dynamic> payload =
        jsonDecode(pending.last.payload) as Map<String, dynamic>;
    expect(payload['repeat_rule'], 'weekly');
    expect(payload.containsKey('title'), isFalse);
  });

  test('schema migration 3 -> 4 adds repeat columns, keeps rows', () async {
    final AppDatabase db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          raw.execute('''
            CREATE TABLE events (
              id TEXT NOT NULL PRIMARY KEY,
              partnership_id TEXT NOT NULL,
              created_by TEXT NOT NULL,
              created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL,
              deleted_at INTEGER NULL,
              title TEXT NOT NULL,
              starts_at INTEGER NOT NULL,
              ends_at INTEGER NULL,
              all_day INTEGER NOT NULL DEFAULT 0,
              location TEXT NULL,
              category TEXT NULL,
              reminder_minutes INTEGER NULL,
              is_pinned INTEGER NOT NULL DEFAULT 0
            )
          ''');
          raw.execute(
            'INSERT INTO events (id, partnership_id, created_by, created_at, '
            'updated_at, title, starts_at, ends_at) VALUES '
            "('old','p','u',1,1,'Old',1000,2000)",
          );
          raw.execute(kListItemsV4Sql);
          raw.execute(kPartnershipsV5Sql);
          raw.execute(kRecurringRulesV6Sql);
          raw.execute('PRAGMA user_version = 3');
        },
      ),
    );
    addTearDown(db.close);

    final EventRow row = (await db.select(db.events).get()).single;
    expect(row.title, 'Old');
    expect(row.endsAt, isNotNull);
    expect(row.repeatRule, RepeatRule.never);
    expect(row.repeatUntil, isNull);
  });

  test(
    'all-day event serializes as noon UTC so it lands on the same calendar '
    'day across time zones, and round-trips to local midnight',
    () async {
      final AppDatabase db = AppDatabase.forTesting();
      addTearDown(db.close);
      await db.eventsDao.upsertEvent(
        EventsCompanion.insert(
          id: 'all-day-1',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          title: 'Holiday',
          startsAt: DateTime(2026, 6, 15),
          endsAt: Value(DateTime(2026, 6, 17)),
          allDay: const Value(true),
        ),
      );
      final EventRow row = (await db.eventsDao.getEvent('all-day-1'))!;
      final Map<String, Object?> json = row.toRemoteJson();
      expect(json['starts_at'], '2026-06-15T12:00:00.000Z');
      expect(json['ends_at'], '2026-06-17T12:00:00.000Z');

      final EventRow back = RemoteJson.toEventRow(json);
      expect(back.startsAt, DateTime(2026, 6, 15));
      expect(back.endsAt, DateTime(2026, 6, 17));
      expect(back.toRemoteJson(), json);

      // Legacy 1.0.0 all-day row (e.g. Belgrade CEST midnight = 22:00Z)
      // falls back to the local calendar day of that instant.
      final DateTime legacyStartUtc = DateTime.utc(2026, 6, 14, 22);
      final DateTime legacyEndUtc = DateTime.utc(2026, 6, 16, 22);
      final Map<String, Object?> legacy = <String, Object?>{
        ...json,
        'starts_at': legacyStartUtc.toIso8601String(),
        'ends_at': legacyEndUtc.toIso8601String(),
      };
      final EventRow legacyBack = RemoteJson.toEventRow(legacy);
      final DateTime expectedStart = legacyStartUtc.toLocal();
      final DateTime expectedEnd = legacyEndUtc.toLocal();
      expect(
        legacyBack.startsAt,
        DateTime(expectedStart.year, expectedStart.month, expectedStart.day),
      );
      expect(
        legacyBack.endsAt,
        DateTime(expectedEnd.year, expectedEnd.month, expectedEnd.day),
      );
    },
  );
}
