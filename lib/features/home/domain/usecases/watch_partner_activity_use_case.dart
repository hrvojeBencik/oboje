import 'package:injectable/injectable.dart';

import '../../../../core/util/clock.dart';
import '../../../../core/util/combine_latest.dart';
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
    return combineLatest4(
      _repository.watchItemsAdded(since, limit: kActivitySourceLimit),
      _repository.watchItemsChecked(since, limit: kActivitySourceLimit),
      _repository.watchExpensesLogged(since, limit: kActivitySourceLimit),
      _repository.watchEventsAdded(since, limit: kActivitySourceLimit),
      (
        List<PartnerActivity> items,
        List<PartnerActivity> checked,
        List<PartnerActivity> expenses,
        List<PartnerActivity> events,
      ) => mergePartnerActivity([...items, ...checked, ...expenses, ...events]),
    );
  }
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
