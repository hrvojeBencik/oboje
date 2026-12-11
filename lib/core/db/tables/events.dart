import 'package:drift/drift.dart';

import '../converters.dart';
import 'synced_table.dart';

/// A calendar event; pinned events show a countdown on Home.
@DataClassName('EventRow')
class Events extends Table with SyncedColumns {
  TextColumn get title => text()();

  /// Start instant for timed events; 12:00 UTC of the calendar day when
  /// [allDay] is true (decoded to local midnight in the app layer).
  DateTimeColumn get startsAt => dateTime()();

  /// Optional end instant for timed events; 12:00 UTC of the inclusive last
  /// calendar day when [allDay] is true.
  DateTimeColumn get endsAt => dateTime().nullable()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get location => text().nullable()();
  TextColumn get category => text().nullable()();
  IntColumn get reminderMinutes => integer().nullable()();

  /// How the event repeats; `never` for a one-off. The rule applies to the
  /// whole series (no per-occurrence exceptions).
  TextColumn get repeatRule =>
      text().map(repeatRuleConverter).withDefault(const Constant('never'))();

  /// Last day (inclusive, stored at 12:00 UTC of the calendar day) a repeating
  /// event may occur on; `null` repeats forever.
  DateTimeColumn get repeatUntil => dateTime().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();

  /// A "just me" event: still visible to the partner, but only its creator
  /// (`createdBy`) may change or delete it, and it sends no push.
  BoolColumn get isPersonal => boolean().withDefault(const Constant(false))();
}
