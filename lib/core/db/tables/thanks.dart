import 'package:drift/drift.dart';

import 'synced_table.dart';

/// A one-tap "thanks" from one partner to the other for something they did
/// (ticked items, paid an expense, planned an event). [createdBy] is the
/// sender; one live thank-you per sender and target.
@DataClassName('ThanksRow')
class Thanks extends Table with SyncedColumns {
  /// The partner who is thanked.
  TextColumn get toUser => text()();

  /// `list_items`, `transaction` or `event`.
  TextColumn get targetKind => text()();

  /// The row being thanked: a list id for `list_items` (the activity line
  /// names a list), a transaction id or an event id.
  TextColumn get targetId => text()();

  /// What to call it in the partner's push and activity line ("Groceries").
  TextColumn get targetLabel => text().nullable()();
}
