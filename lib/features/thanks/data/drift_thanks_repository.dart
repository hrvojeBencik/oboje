import 'package:drift/drift.dart' show Value;
import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/db/app_database.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/util/clock.dart';
import '../../../core/util/ids.dart';
import '../domain/thanks_repository.dart';
import '../domain/thanks_target.dart';

/// [ThanksRepository] over the local Drift `thanks` table; every write is
/// also enqueued for sync (see `ThanksDao`).
@LazySingleton(as: ThanksRepository)
class DriftThanksRepository implements ThanksRepository {
  DriftThanksRepository(this._db, this._current, this._clock);

  final AppDatabase _db;
  final CurrentPartnership _current;
  final Clock _clock;

  @override
  Stream<Set<String>> watchSentKeys() {
    final String? partnershipId = _current.partnershipId;
    final String? userId = _current.userId;
    if (partnershipId == null || userId == null || _current.partnerId == null) {
      return Stream.value(const <String>{});
    }
    return _db.thanksDao
        .watchSentBy(partnershipId, userId)
        .map(
          (List<ThanksRow> rows) => <String>{
            for (final ThanksRow r in rows)
              if (ThanksKind.fromWire(r.targetKind) case final ThanksKind k)
                thanksKey(k, r.targetId),
          },
        );
  }

  @override
  Future<void> thank({
    required ThanksKind kind,
    required String targetId,
    String? label,
  }) async {
    final String? partnershipId = _current.partnershipId;
    final String? userId = _current.userId;
    final String? partnerId = _current.partnerId;
    if (partnershipId == null || userId == null || partnerId == null) return;
    if (await _db.thanksDao.hasThanked(userId, kind.wire, targetId)) return;
    final DateTime now = _clock.now().toUtc();
    final String trimmed = (label ?? '').trim();
    await _db.thanksDao.insertThanks(
      ThanksCompanion.insert(
        // Derived, so two devices of the same user converge on one row.
        id: deterministicId(userId, thanksKey(kind, targetId)),
        partnershipId: partnershipId,
        createdBy: userId,
        createdAt: now,
        updatedAt: now,
        toUser: partnerId,
        targetKind: kind.wire,
        targetId: targetId,
        targetLabel: Value(trimmed.isEmpty ? null : trimmed),
      ),
    );
    Analytics.track(
      AnalyticsEvent.thanksSent,
      props: <String, Object?>{'target': kind.name},
    );
  }
}
