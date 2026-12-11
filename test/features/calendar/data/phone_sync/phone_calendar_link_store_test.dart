import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_link_store.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';

PhoneLink _link(String id, {String space = 'p1', String fp = 'o'}) => PhoneLink(
  eventId: id,
  partnershipId: space,
  calendarId: 'cal',
  deviceEventId: 'dev-$id',
  obojeFp: fp,
  deviceFp: 'd',
  syncedAt: DateTime.utc(2026, 3, 15),
);

void main() {
  late AppDatabase db;
  late PhoneCalendarLinkStore store;

  setUp(() {
    db = AppDatabase.forTesting();
    store = PhoneCalendarLinkStore(db);
  });

  tearDown(() => db.close());

  test('saves, replaces and removes links', () async {
    await store.save(_link('a'));
    await store.save(_link('b'));
    await store.save(_link('a', fp: 'changed'));

    final List<PhoneLink> all = await store.all();
    expect(all, hasLength(2));
    expect(
      all.firstWhere((PhoneLink l) => l.eventId == 'a').obojeFp,
      'changed',
    );
    expect(
      all.first.syncedAt.isAtSameMomentAs(DateTime.utc(2026, 3, 15)),
      isTrue,
    );

    await store.remove('a');
    expect((await store.all()).single.eventId, 'b');
    await store.removeAll();
    expect(await store.all(), isEmpty);
  });

  test('counts the links of one space and lists the phone ids', () async {
    await store.save(_link('a'));
    await store.save(_link('b'));
    await store.save(_link('c', space: 'p2'));

    expect(await store.watchCount('p1').first, 2);
    expect(await store.watchDeviceEventIds().first, {
      'dev-a',
      'dev-b',
      'dev-c',
    });
  });

  test('leaving a space clears the links', () async {
    await store.save(_link('a'));
    await db.clearPartnershipData();
    expect(await store.all(), isEmpty);
  });
}
