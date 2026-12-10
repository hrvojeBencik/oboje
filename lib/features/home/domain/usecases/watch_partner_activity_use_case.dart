import 'package:injectable/injectable.dart';

import '../../../../core/util/clock.dart';
import '../../../../core/util/combine_latest.dart';
import '../../../thanks/domain/thanks_target.dart';
import '../partner_activity.dart';
import '../repositories/partner_activity_repository.dart';

/// How far back Home's "Recent activity" looks.
const Duration kActivityWindow = Duration(days: 14);

/// Rows shown on Home.
const int kActivityMaxRows = 5;

/// Items added to one list within this gap of each other are one row.
const Duration kActivityBurstGap = Duration(minutes: 5);

/// Raw rows read per source: enough that bursts still leave
/// [kActivityMaxRows] distinct rows after grouping.
const int kActivitySourceLimit = 50;

/// Merges the per-source streams of [PartnerActivityRepository]
/// into Home's "Recent activity": newest first, bursts of item additions
/// or check-offs to the same list collapsed, at most [kActivityMaxRows] rows.
@injectable
class WatchPartnerActivityUseCase {
  const WatchPartnerActivityUseCase(this._repository, this._clock);

  final PartnerActivityRepository _repository;
  final Clock _clock;

  Stream<List<PartnerActivity>> call() {
    final DateTime since = _clock.now().subtract(kActivityWindow);
    final Stream<List<PartnerActivity>> actions = combineLatest4(
      _repository.watchItemsAdded(since, limit: kActivitySourceLimit),
      _repository.watchItemsChecked(since, limit: kActivitySourceLimit),
      _repository.watchExpensesLogged(since, limit: kActivitySourceLimit),
      _repository.watchEventsAdded(since, limit: kActivitySourceLimit),
      (
        List<PartnerActivity> items,
        List<PartnerActivity> checked,
        List<PartnerActivity> expenses,
        List<PartnerActivity> events,
      ) => [...items, ...checked, ...expenses, ...events],
    );
    return combineLatest3(
      actions,
      _repository.watchThanksReceived(since, limit: kActivitySourceLimit),
      _repository.watchThankedKeys(),
      (
        List<PartnerActivity> actions,
        List<PartnerActivity> thanks,
        Set<String> thankedKeys,
      ) => markThanked(
        mergePartnerActivity([...actions, ...thanks]),
        thankedKeys,
      ),
    );
  }
}

/// What a thank-you for [a] would be about, or `null` for rows that can't
/// be thanked (added items, a thank-you from the partner).
({ThanksKind kind, String id, String? label})? thanksTargetOf(
  PartnerActivity a,
) {
  switch (a.kind) {
    case PartnerActivityKind.itemsChecked:
      final String? itemId = a.itemId;
      return itemId == null
          ? null
          : (kind: ThanksKind.listItems, id: itemId, label: a.listName);
    case PartnerActivityKind.expenseLogged:
      final String note = (a.transaction?.note ?? '').trim();
      return (
        kind: ThanksKind.transaction,
        id: a.targetId,
        label: note.isEmpty ? a.categoryName : note,
      );
    case PartnerActivityKind.eventAdded:
      return (kind: ThanksKind.event, id: a.targetId, label: a.eventTitle);
    case PartnerActivityKind.itemsAdded:
    case PartnerActivityKind.thanked:
      return null;
  }
}

/// Marks the rows the user already thanked for ([thankedKeys] holds
/// `thanksKey`s).
List<PartnerActivity> markThanked(
  List<PartnerActivity> rows,
  Set<String> thankedKeys,
) {
  if (thankedKeys.isEmpty) return rows;
  return [
    for (final PartnerActivity a in rows)
      if (thanksTargetOf(a) case final target?)
        a.copyWith(
          thanked: thankedKeys.contains(thanksKey(target.kind, target.id)),
        )
      else
        a,
  ];
}

/// Sorts [all] newest first, collapses each burst of `itemsAdded` (and, separately,
/// `itemsChecked`) rows for one list (every item within [gap] of the previous one in the burst)
/// into a single row counting them, and keeps the first [limit] rows.
List<PartnerActivity> mergePartnerActivity(
  Iterable<PartnerActivity> all, {
  int limit = kActivityMaxRows,
  Duration gap = kActivityBurstGap,
}) {
  final List<PartnerActivity> sorted = [...all]
    ..sort((a, b) => b.at.compareTo(a.at));

  final List<PartnerActivity> out = <PartnerActivity>[];
  // Per kind and list: index of its open burst in [out] and the burst's oldest time.
  final Map<(PartnerActivityKind, String), ({int index, DateTime oldest})>
  open = {};

  for (final PartnerActivity a in sorted) {
    if (a.kind != PartnerActivityKind.itemsAdded &&
        a.kind != PartnerActivityKind.itemsChecked) {
      out.add(a);
      continue;
    }
    final ({int index, DateTime oldest})? burst = open[(a.kind, a.targetId)];
    if (burst != null && burst.oldest.difference(a.at) <= gap) {
      out[burst.index] = out[burst.index].copyWith(
        count: out[burst.index].count + a.count,
      );
      open[(a.kind, a.targetId)] = (index: burst.index, oldest: a.at);
    } else {
      open[(a.kind, a.targetId)] = (index: out.length, oldest: a.at);
      out.add(a);
    }
  }
  return out.take(limit).toList();
}
