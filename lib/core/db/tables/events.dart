import 'package:drift/drift.dart';

import 'synced_table.dart';

/// A calendar event; pinned events show a countdown on Home.
@DataClassName('EventRow')
class Events extends Table with SyncedColumns {
  TextColumn get title => text()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get location => text().nullable()();
  TextColumn get category => text().nullable()();
  IntColumn get reminderMinutes => integer().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
}
