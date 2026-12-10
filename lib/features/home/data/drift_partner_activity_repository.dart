import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/date_only.dart';
import '../../../core/session/current_partnership.dart';
import '../../finance/data/mappers/finance_mappers.dart';
import '../../thanks/domain/thanks_repository.dart';
import '../domain/partner_activity.dart';
import '../domain/repositories/partner_activity_repository.dart';

/// [PartnerActivityRepository] over the local Drift tables: one bounded
/// query per source table (`ListsDao.watchItemsCreatedBy`,
/// `FinanceDao.watchExpensesCreatedBy`, `EventsDao.watchCreatedBy`),
/// filtered to rows created by the current partner. With no active
/// partner (signed out, former partner) every stream is empty.
@LazySingleton(as: PartnerActivityRepository)
class DriftPartnerActivityRepository implements PartnerActivityRepository {
  DriftPartnerActivityRepository(this._db, this._current, this._thanks);

  final AppDatabase _db;
  final CurrentPartnership _current;
  final ThanksRepository _thanks;

  @override
  Stream<List<PartnerActivity>> watchItemsAdded(
    DateTime since, {
    required int limit,
  }) {
    final (String, String)? ids = _ids();
    if (ids == null) return Stream.value(const <PartnerActivity>[]);
    return _db.listsDao
        .watchItemsCreatedBy(ids.$1, ids.$2, since, limit: limit)
        .map(
          (rows) => [
            for (final r in rows)
              PartnerActivity(
                kind: PartnerActivityKind.itemsAdded,
                targetId: r.item.listId,
                at: r.item.createdAt,
                listName: r.listName,
                itemText: r.item.itemText,
              ),
          ],
        );
  }

  @override
  Stream<List<PartnerActivity>> watchItemsChecked(
    DateTime since, {
    required int limit,
  }) {
    final (String, String)? ids = _ids();
    if (ids == null) return Stream.value(const <PartnerActivity>[]);
    return _db.listsDao
        .watchItemsCheckedBy(ids.$1, ids.$2, since, limit: limit)
        .map(
          (rows) => [
            for (final r in rows)
              PartnerActivity(
                kind: PartnerActivityKind.itemsChecked,
                targetId: r.item.listId,
                at: r.item.checkedAt!,
                listName: r.listName,
                itemText: r.item.itemText,
                itemId: r.item.id,
              ),
          ],
        );
  }

  @override
  Stream<List<PartnerActivity>> watchExpensesLogged(
    DateTime since, {
    required int limit,
  }) {
    final (String, String)? ids = _ids();
    if (ids == null) return Stream.value(const <PartnerActivity>[]);
    return _db.financeDao
        .watchExpensesCreatedBy(ids.$1, ids.$2, since, limit: limit)
        .map(
          (rows) => [
            for (final r in rows)
              PartnerActivity(
                kind: PartnerActivityKind.expenseLogged,
                targetId: r.transaction.id,
                at: r.transaction.createdAt,
                amount: r.transaction.amount,
                categoryName: r.categoryName,
                transaction: r.transaction.toEntity(),
              ),
          ],
        );
  }

  @override
  Stream<List<PartnerActivity>> watchEventsAdded(
    DateTime since, {
    required int limit,
  }) {
    final (String, String)? ids = _ids();
    if (ids == null) return Stream.value(const <PartnerActivity>[]);
    return _db.eventsDao
        .watchCreatedBy(ids.$1, ids.$2, since, limit: limit)
        .map(
          (rows) => [
            for (final r in rows)
              PartnerActivity(
                kind: PartnerActivityKind.eventAdded,
                targetId: r.id,
                at: r.createdAt,
                eventTitle: r.title,
                eventStartsAt: r.allDay
                    ? calendarDateFromStorage(r.startsAt)
                    : r.startsAt.toLocal(),
              ),
          ],
        );
  }

  @override
  Stream<List<PartnerActivity>> watchThanksReceived(
    DateTime since, {
    required int limit,
  }) {
    final (String, String)? ids = _ids();
    final String? me = _current.userId;
    if (ids == null || me == null) {
      return Stream.value(const <PartnerActivity>[]);
    }
    return _db.thanksDao
        .watchReceived(ids.$1, me, since, limit: limit)
        .map(
          (rows) => [
            for (final r in rows)
              if (r.createdBy == ids.$2)
                PartnerActivity(
                  kind: PartnerActivityKind.thanked,
                  targetId: r.targetId,
                  at: r.createdAt,
                  thanksLabel: r.targetLabel,
                ),
          ],
        );
  }

  @override
  Stream<Set<String>> watchThankedKeys() => _thanks.watchSentKeys();

  /// `(partnershipId, partnerId)`, or null when there is no partner.
  (String, String)? _ids() {
    final String? partnershipId = _current.partnershipId;
    final String? partnerId = _current.partnerId;
    if (partnershipId == null || partnerId == null) return null;
    return (partnershipId, partnerId);
  }
}
