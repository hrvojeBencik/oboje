import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/converters.dart';
import '../../../core/db/remote_json.dart';
import '../../../core/prefs/hint_store.dart';
import '../../../core/sync/remote_store.dart';
import '../../../core/util/clock.dart';
import '../../../core/util/ids.dart';
import '../../auth/domain/entities/auth_user.dart';
import '../../onboarding/domain/first_run_gate.dart';
import '../../pairing/domain/entities/partnership.dart';
import 'guest_default_categories.dart';
import 'partnership_from_row.dart';

part 'guest_adoption.dart';

/// The guest and their solo space, as mirrored in Drift.
typedef GuestSpace = ({AuthUser user, Partnership partnership});

/// The guest space: Oboje without an account (`docs/adr/0007`). A solo space
/// with device-made user and partnership ids, in the same tables as any
/// space, marked by `SyncStateDao.guestUserId`. Nothing in it is sent to the
/// server until [adopt] moves it into a signed-in user's space.
///
/// [adopt] lives in `guest_adoption.dart` (a `part` of this library).
@lazySingleton
class GuestSpaceService {
  GuestSpaceService(this._db, this._remote, this._hints, this._clock);

  final AppDatabase _db;
  final RemoteStore _remote;
  final HintStore _hints;
  final Clock _clock;

  /// Server tables whose live rows mean a space has been used.
  static const List<String> _contentTables = <String>[
    'lists',
    'transactions',
    'recurring_rules',
    'funds',
    'events',
  ];

  /// Creates the guest space, in one transaction and without outbox rows.
  /// No-op when there is one already.
  Future<void> start({required String currency}) {
    return _db.transaction(() async {
      if (await _db.syncStateDao.guestUserId() != null) return;
      final String userId = newId();
      final String partnershipId = newId();
      final DateTime now = _clock.now().toUtc();
      await _db.syncStateDao.setGuestUserId(userId);
      await _db.syncStateDao.setOwnerUserId(userId);
      await _db.syncStateDao.setSyncedPartnershipId(partnershipId);
      await _db
          .into(_db.profiles)
          .insert(ProfileRow(userId: userId, displayName: '', updatedAt: now));
      await _db
          .into(_db.partnerships)
          .insert(
            PartnershipRow(
              id: partnershipId,
              user1Id: userId,
              inviteCode: '',
              inviteExpiresAt: now,
              status: PartnershipStatus.pending,
              currency: currency,
              createdAt: now,
              updatedAt: now,
            ),
          );
      for (final category in guestDefaultCategories) {
        await _db
            .into(_db.categories)
            .insert(
              CategoryRow(
                id: newId(),
                partnershipId: partnershipId,
                createdBy: userId,
                createdAt: now,
                updatedAt: now,
                name: category.name,
                icon: category.icon,
                color: category.color,
                kind: category.kind,
              ),
            );
      }
      // There is nothing to pull: screens must not wait for it.
      await _db.syncStateDao.markInitialPullDone(partnershipId);
    });
  }

  /// The guest space, or null when the local data is not one.
  Future<GuestSpace?> current() async {
    final PartnershipRow? row = await _partnershipRow();
    if (row == null) return null;
    return (
      user: AuthUser(id: row.user1Id, email: '', isGuest: true),
      partnership: partnershipFromRow(row),
    );
  }

  Future<PartnershipRow?> _partnershipRow() async {
    final String? userId = await _db.syncStateDao.guestUserId();
    if (userId == null) return null;
    return (_db.select(_db.partnerships)
          ..where((t) => t.user1Id.equals(userId))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Whether the guest space holds anything worth bringing along: a list, a
  /// transaction, a recurring rule, a savings goal or an event that is not
  /// deleted, or a category that is not one of the default ones.
  Future<bool> hasData() async {
    final String? id = (await _partnershipRow())?.id;
    if (id == null) return false;
    return await _hasLiveRows(_db.lists, id) ||
        await hasMoney() ||
        await _hasLiveRows(_db.funds, id) ||
        await _hasLiveRows(_db.events, id) ||
        await _hasOwnCategory(id);
  }

  Future<bool> _hasOwnCategory(String partnershipId) async {
    final List<CategoryRow> rows =
        await (_db.select(_db.categories)..where(
              (t) =>
                  t.partnershipId.equals(partnershipId) & t.deletedAt.isNull(),
            ))
            .get();
    return rows.any(
      (row) => !guestDefaultCategories.any(
        (c) => c.name == row.name && c.kind == row.kind,
      ),
    );
  }

  /// Whether it holds live transactions or recurring rules, which carry no
  /// currency of their own.
  Future<bool> hasMoney() async {
    final String? id = (await _partnershipRow())?.id;
    if (id == null) return false;
    return await _hasLiveRows(_db.transactions, id) ||
        await _hasLiveRows(_db.recurringRules, id);
  }

  Future<bool> _hasLiveRows(
    TableInfo<Table, Insertable<dynamic>> table,
    String partnershipId,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT 1 FROM ${table.actualTableName} '
          'WHERE partnership_id = ? AND deleted_at IS NULL LIMIT 1',
          variables: [Variable<String>(partnershipId)],
        )
        .get();
    return rows.isNotEmpty;
  }

  /// Whether the server holds nothing in [partnershipId] yet (the default
  /// categories do not count). Needs the network; throws without it.
  Future<bool> isRemoteSpaceEmpty(String partnershipId) async {
    for (final String table in _contentTables) {
      final rows = await _remote.pullSince(table, partnershipId, null);
      if (rows.any((change) => change.row['deleted_at'] == null)) return false;
    }
    return true;
  }

  Future<void> setCurrency(String currency) =>
      _writePartnership(PartnershipsCompanion(currency: Value(currency)));

  Future<void> setMonthlyBudget(int? cents) => _writePartnership(
    PartnershipsCompanion(monthlyBudgetCents: Value(cents)),
  );

  /// Writes the guest's partnership row only, never the outbox.
  Future<void> _writePartnership(PartnershipsCompanion changes) async {
    final String? id = (await _partnershipRow())?.id;
    if (id == null) return;
    await (_db.update(_db.partnerships)..where((t) => t.id.equals(id))).write(
      changes.copyWith(updatedAt: Value(_clock.now().toUtc())),
    );
  }

  /// Deletes the photos the guest added from this phone, before their rows go.
  /// Best effort.
  Future<void> deletePhotos() async {
    final String? id = (await _partnershipRow())?.id;
    if (id == null) return;
    final List<AttachmentRow> photos = await (_db.select(
      _db.attachments,
    )..where((t) => t.partnershipId.equals(id))).get();
    for (final AttachmentRow photo in photos) {
      final String? path = photo.localPath;
      if (path == null) continue;
      try {
        await File(path).delete();
      } on FileSystemException catch (error) {
        debugPrint('GuestSpaceService: deleting a photo failed: $error');
      }
    }
  }

  /// Removes the guest's rows and markers, in one transaction, leaving
  /// everything of a signed-in user alone. Does nothing when [stillWanted]
  /// answers false by the time the database is free.
  Future<bool> discard({bool Function()? stillWanted}) {
    return _db.transaction(() async {
      if (stillWanted != null && !stillWanted()) return false;
      final PartnershipRow? guest = await _partnershipRow();
      if (guest == null) return false;
      final List<String> rowIds = <String>[];
      for (final _GuestTable table in _tables) {
        for (final row in await table.rows(guest.id)) {
          rowIds.add(row['id']! as String);
          await table.delete(row['id']! as String);
        }
      }
      await (_db.delete(_db.outbox)..where((t) => t.rowId.isIn(rowIds))).go();
      await (_db.delete(
        _db.phoneCalendarLinks,
      )..where((t) => t.partnershipId.equals(guest.id))).go();
      await _deleteGuestRows(guest);
      if (await _db.syncStateDao.ownerUserId() == guest.user1Id) {
        await _db.syncStateDao.clearOwnerUserId();
      }
      if (await _db.syncStateDao.syncedPartnershipId() == guest.id) {
        await _db.syncStateDao.clearSyncedPartnershipId();
      }
      await _db.syncStateDao.clearInitialPull(guest.id);
      await _db.syncStateDao.clearGuestUserId();
      return true;
    });
  }

  /// The guest's profile and partnership rows.
  Future<void> _deleteGuestRows(PartnershipRow guest) async {
    await (_db.delete(
      _db.profiles,
    )..where((t) => t.userId.equals(guest.user1Id))).go();
    await (_db.delete(
      _db.partnerships,
    )..where((t) => t.id.equals(guest.id))).go();
  }
}
