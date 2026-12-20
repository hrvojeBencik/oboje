import 'package:drift/drift.dart';

import '../converters.dart';

/// A partnership pairing (at most) two users; `id` identifies the
/// partnership itself, so it is not partnership-scoped.
@DataClassName('PartnershipRow')
class Partnerships extends Table {
  TextColumn get id => text()();
  TextColumn get user1Id => text()();
  TextColumn get user2Id => text().nullable()();
  TextColumn get inviteCode => text()();
  DateTimeColumn get inviteExpiresAt => dateTime()();
  TextColumn get status => text().map(partnershipStatusConverter)();
  TextColumn get currency => text()();
  DateTimeColumn get connectedAt => dateTime().nullable()();
  DateTimeColumn get archivedAt => dateTime().nullable()();

  /// Oboje Plus entitlement end, set server-side only (never by the client).
  DateTimeColumn get plusUntil => dateTime().nullable()();

  /// `app_store`, `play_store` or `promo`.
  TextColumn get plusSource => text().nullable()();

  /// Optional couple-level monthly spending limit in minor units (null: unset).
  IntColumn get monthlyBudgetCents => integer().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
