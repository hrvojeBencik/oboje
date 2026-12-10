import 'package:injectable/injectable.dart';

import '../../../core/prefs/hint_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/util/clock.dart';
import 'month_recap.dart';
import 'recap_repository.dart';

/// How many days at the start of a new month the previous month's recap card
/// is offered on Home (days 1..7 inclusive).
const int kRecapWindowDays = 7;

/// The calendar month to recap on [now] (first day of the previous month at
/// local midnight), or `null` outside the first [kRecapWindowDays] days of the
/// month.
DateTime? recapMonthFor(DateTime now) {
  final DateTime local = now.toLocal();
  if (local.day < 1 || local.day > kRecapWindowDays) return null;
  return DateTime(local.year, local.month - 1);
}

/// Local preference key marking [month]'s recap as dismissed or finished for
/// [partnershipId].
String recapSeenKey(String partnershipId, DateTime month) {
  final String m = month.month.toString().padLeft(2, '0');
  return 'recap_seen:$partnershipId:${month.year}-$m';
}

/// Decides whether Home should offer the monthly recap card right now, and
/// remembers once the user dismisses the card or finishes the recap.
@injectable
class RecapGate {
  const RecapGate(this._repository, this._hints, this._current, this._clock);

  final RecapRepository _repository;
  final HintStore _hints;
  final CurrentPartnership _current;
  final Clock _clock;

  /// Returns the previous month's [MonthRecap] when inside the first 7 days of
  /// the month, not yet dismissed/finished, and non-empty; `null` otherwise.
  Future<MonthRecap?> pendingRecap() async {
    final DateTime? month = recapMonthFor(_clock.now());
    final String? pid = _current.partnershipId;
    if (month == null || pid == null) return null;
    if (await _hints.isClaimed(recapSeenKey(pid, month))) return null;
    final MonthRecap? recap = await _repository.load(month);
    if (recap == null || recap.isEmpty) return null;
    return recap;
  }

  /// Persists that [month]'s recap should not be offered again for the current
  /// partnership.
  Future<void> markSeen(DateTime month) async {
    final String? pid = _current.partnershipId;
    if (pid == null) return;
    await _hints.claim(recapSeenKey(pid, month));
  }
}
