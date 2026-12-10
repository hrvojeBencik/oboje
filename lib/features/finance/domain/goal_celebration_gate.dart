import 'package:injectable/injectable.dart';

import '../../../core/prefs/hint_store.dart';
import '../../../core/session/current_partnership.dart';
import 'entities/fund.dart';
import 'fund_goal.dart';
import 'usecases/watch_funds_use_case.dart';

/// Tracks which reached savings goals have already been celebrated on this
/// device (stored in [HintStore], never synced), so both partners get the
/// celebration once — including the partner whose phone learns about a
/// reached goal via sync.
@injectable
class GoalCelebrationGate {
  const GoalCelebrationGate(this._hints, this._watchFunds, this._current);

  final HintStore _hints;
  final WatchFundsUseCase _watchFunds;
  final CurrentPartnership _current;

  /// Set once the goals that were already reached have been recorded.
  static const String stockTakenKey = 'goal_celebration_stock_taken';

  /// Local preference key for [fundId].
  static String keyFor(String fundId) => 'goal_celebrated:$fundId';

  /// Live stream of funds for the active partnership, or empty when signed out.
  Stream<List<Fund>> watchFunds() {
    if (!_current.isActive) return Stream<List<Fund>>.value(const <Fund>[]);
    return _watchFunds();
  }

  /// First fund in [funds] that has reached its goal and has not been
  /// celebrated on this device yet, or `null` when none are pending.
  ///
  /// The first call on a device only takes stock: goals reached before this
  /// version are old news and are marked as celebrated without a sheet.
  Future<Fund?> nextPending(Iterable<Fund> funds) async {
    if (await _hints.claim(stockTakenKey)) {
      for (final Fund fund in funds) {
        if (hasGoal(fund) &&
            goalReached(balance: fund.balance, target: fund.targetAmount)) {
          await _hints.claim(keyFor(fund.id));
        }
      }
      return null;
    }
    for (final Fund fund in funds) {
      if (!hasGoal(fund)) continue;
      if (!goalReached(balance: fund.balance, target: fund.targetAmount)) {
        continue;
      }
      if (!await _hints.isClaimed(keyFor(fund.id))) {
        return fund;
      }
    }
    return null;
  }

  /// Marks [fundId] as celebrated on this device. Returns `true` only the
  /// first time it is claimed.
  Future<bool> claim(String fundId) => _hints.claim(keyFor(fundId));

  /// Whether [fundId] was already celebrated on this device.
  Future<bool> isCelebrated(String fundId) => _hints.isClaimed(keyFor(fundId));
}
