import 'package:drift/drift.dart';

/// Device-only bookkeeping for the two-way phone calendar sync: which phone
/// calendar event mirrors which Oboje event, and what both sides looked like
/// at the last sync (so a change on either side can be told apart). Never
/// synced; a different phone keeps its own links.
@DataClassName('PhoneCalendarLinkRow')
class PhoneCalendarLinks extends Table {
  /// The Oboje event (`events.id`).
  TextColumn get eventId => text()();
  TextColumn get partnershipId => text()();

  /// The phone calendar holding the copy.
  TextColumn get calendarId => text()();

  /// The phone's event id; for a repeating event the series id.
  TextColumn get deviceEventId => text()();

  /// Fingerprint of the Oboje event's synced fields at the last sync.
  TextColumn get obojeFp => text()();

  /// Fingerprint of the phone event's fields at the last sync.
  TextColumn get deviceFp => text()();
  DateTimeColumn get syncedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {eventId};
}
