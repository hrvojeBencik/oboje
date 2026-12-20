// DriftRemoteException is only exported from drift's experimental
// `remote` library; it is the type every background-isolate failure
// arrives as, so there is no stable alternative to match on.
// ignore_for_file: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:sqlite3/sqlite3.dart' show SqliteException;

/// SQLite extended result code for a violated `UNIQUE` constraint (see
/// https://sqlite.org/rescode.html#constraint_unique).
const int sqliteConstraintUnique = 2067;

/// The [SqliteException] behind [error], or null when it isn't one.
///
/// The app opens its database with `drift_flutter`'s `driftDatabase`,
/// which runs SQLite in a background isolate: a failing statement then
/// reaches the caller as a [DriftRemoteException] whose `remoteCause` is
/// the [SqliteException]. Tests use an in-isolate database, where the
/// [SqliteException] is thrown directly. Catching only [SqliteException]
/// therefore passes every test and misses every real failure; match on
/// this instead.
SqliteException? sqliteCause(Object error) => switch (error) {
  SqliteException() => error,
  DriftRemoteException(:final Object remoteCause) => sqliteCause(remoteCause),
  _ => null,
};

/// Whether [error] is a violated `UNIQUE` constraint, thrown directly or
/// from the background database isolate.
bool isUniqueViolation(Object error) =>
    sqliteCause(error)?.extendedResultCode == sqliteConstraintUnique;
