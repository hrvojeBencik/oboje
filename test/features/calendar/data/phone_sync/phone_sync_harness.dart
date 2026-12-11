import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_prefs_store.dart';
import 'package:oboje_app/core/testing/fake_device_calendar_source.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_link_store.dart';
import 'package:oboje_app/features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import 'package:oboje_app/features/calendar/data/repositories/drift_events_repository.dart';
import 'package:oboje_app/features/calendar/domain/device_calendar_source.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/phone_sync/phone_sync_models.dart';

/// A clock tests can move.
class MovableClock implements Clock {
  MovableClock(this.value);
  DateTime value;

  @override
  DateTime now() => value;
}

/// The sync service wired to a real in-memory Drift database, the fake
/// phone and Plus, with no debounce.
class PhoneSyncHarness {
  PhoneSyncHarness() {
    current.set(
      partnershipId: 'p1',
      userId: 'me',
      partnerId: 'partner',
      currency: 'EUR',
      user1Id: 'me',
    );
    store.until = clock.value.add(const Duration(days: 365));
    plus = PlusAccess(current, clock, store);
    repo = DriftEventsRepository(db, current, clock);
    links = PhoneCalendarLinkStore(db);
    phone
      ..currentAccess = DeviceCalendarAccess.granted
      ..phoneCalendars = const <DeviceCalendarInfo>[
        DeviceCalendarInfo(
          id: 'work',
          name: 'Work',
          accountType: 'caldav',
          accountName: 'me@gmail.com',
        ),
      ];
    service = PhoneCalendarSyncService(
      phone,
      prefs,
      links,
      repo,
      current,
      plus,
      clock,
      debounce: Duration.zero,
      pullInterval: Duration.zero,
    );
    Analytics.debugRecorder = recorded.add;
  }

  final AppDatabase db = AppDatabase.forTesting();
  final CurrentPartnership current = CurrentPartnership();
  final MovableClock clock = MovableClock(DateTime(2026, 3, 15, 12));
  final StoreEntitlement store = StoreEntitlement();
  final FakeDeviceCalendarSource phone = FakeDeviceCalendarSource();
  final FakeDeviceCalendarPrefsStore prefs = FakeDeviceCalendarPrefsStore();
  final List<AnalyticsRecord> recorded = <AnalyticsRecord>[];
  late final PlusAccess plus;
  late final DriftEventsRepository repo;
  late final PhoneCalendarLinkStore links;
  late final PhoneCalendarSyncService service;

  Future<void> dispose() async {
    Analytics.debugRecorder = null;
    await service.stop();
    await db.close();
  }

  /// Lets streams, timers and the queue finish.
  Future<void> settle() async {
    for (int i = 0; i < 6; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await service.idle();
    }
  }

  Future<Event> add(
    String title, {
    DateTime? start,
    DateTime? end,
    bool allDay = false,
    RepeatRule rule = RepeatRule.never,
    bool personal = false,
  }) => repo.addEvent(
    title: title,
    startsAt: start ?? DateTime(2026, 3, 20, 19),
    endsAt: end,
    allDay: allDay,
    repeatRule: rule,
    isPersonal: personal,
  );

  /// An event the partner made.
  Future<void> addByPartner(String id, String title, {bool personal = false}) =>
      db.eventsDao.upsertEvent(
        EventsCompanion.insert(
          id: id,
          partnershipId: 'p1',
          createdBy: 'partner',
          createdAt: clock.value,
          updatedAt: clock.value,
          title: title,
          startsAt: DateTime(2026, 3, 21, 18),
          isPersonal: Value(personal),
        ),
      );

  /// The event as Oboje has it, or `null` once deleted.
  Future<Event?> event(String id) => repo.watchEvent(id).first;

  /// Whether the row is soft-deleted.
  Future<bool> isDeleted(String id) async {
    final List<EventRow> rows = await db.select(db.events).get();
    return rows.singleWhere((EventRow r) => r.id == id).deletedAt != null;
  }

  Future<List<PhoneLink>> allLinks() => links.all();

  Future<PhoneLink> linkOf(String eventId) async =>
      (await links.all()).singleWhere((PhoneLink l) => l.eventId == eventId);

  FakePhoneEvent copyOf(String deviceEventId) => phone.stored[deviceEventId]!;

  Future<int> outboxCount() async =>
      (await db.outboxDao.pending(limit: 1000)).length;

  List<AnalyticsRecord> tracked(String type) => <AnalyticsRecord>[
    for (final AnalyticsRecord r in recorded)
      if (r.type == type) r,
  ];
}
