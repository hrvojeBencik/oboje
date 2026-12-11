import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../domain/phone_sync/phone_sync_models.dart';

/// Reads and writes the device-only `phone_calendar_links` table: which
/// phone event mirrors which Oboje event. Never synced, no outbox.
@lazySingleton
class PhoneCalendarLinkStore {
  PhoneCalendarLinkStore(this._db);

  final AppDatabase _db;

  static PhoneLink _toLink(PhoneCalendarLinkRow r) => PhoneLink(
    eventId: r.eventId,
    partnershipId: r.partnershipId,
    calendarId: r.calendarId,
    deviceEventId: r.deviceEventId,
    obojeFp: r.obojeFp,
    deviceFp: r.deviceFp,
    syncedAt: r.syncedAt,
  );

  /// Every link on this phone, of any space.
  Future<List<PhoneLink>> all() async => <PhoneLink>[
    for (final PhoneCalendarLinkRow r
        in await _db.select(_db.phoneCalendarLinks).get())
      _toLink(r),
  ];

  /// How many events of [partnershipId] are in the phone.
  Future<int> count(String partnershipId) async {
    final Expression<int> count = _db.phoneCalendarLinks.eventId.count();
    final JoinedSelectStatement<HasResultSet, dynamic> query =
        _db.selectOnly(_db.phoneCalendarLinks)
          ..addColumns(<Expression<Object>>[count])
          ..where(_db.phoneCalendarLinks.partnershipId.equals(partnershipId));
    return (await query.getSingle()).read(count) ?? 0;
  }

  /// The phone event ids (series ids for repeating events) of
  /// [partnershipId]'s copies.
  Future<Set<String>> deviceEventIdsOf(String partnershipId) async {
    final List<PhoneCalendarLinkRow> rows = await (_db.select(
      _db.phoneCalendarLinks,
    )..where((t) => t.partnershipId.equals(partnershipId))).get();
    return <String>{for (final PhoneCalendarLinkRow r in rows) r.deviceEventId};
  }

  Future<void> save(PhoneLink link) => _db
      .into(_db.phoneCalendarLinks)
      .insertOnConflictUpdate(
        PhoneCalendarLinksCompanion.insert(
          eventId: link.eventId,
          partnershipId: link.partnershipId,
          calendarId: link.calendarId,
          deviceEventId: link.deviceEventId,
          obojeFp: link.obojeFp,
          deviceFp: link.deviceFp,
          syncedAt: link.syncedAt,
        ),
      );

  Future<void> remove(String eventId) => (_db.delete(
    _db.phoneCalendarLinks,
  )..where((t) => t.eventId.equals(eventId))).go();

  Future<void> removeAll() => _db.delete(_db.phoneCalendarLinks).go();
}
