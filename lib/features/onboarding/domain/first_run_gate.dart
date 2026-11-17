import 'package:injectable/injectable.dart';

import '../../../core/prefs/hint_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../calendar/domain/usecases/watch_all_events_use_case.dart';
import '../../finance/domain/usecases/watch_transactions_use_case.dart';
import '../../lists/domain/usecases/watch_lists_use_case.dart';

/// Decides whether the first-run onboarding screen is shown. It is shown at
/// most once per user on this device: the "seen" flag is claimed in
/// [HintStore] the first time the question is asked, whatever the answer.
/// A couple that already has a list, an expense or an event (the partner
/// set things up first) never sees it.
@injectable
class FirstRunGate {
  const FirstRunGate(
    this._hints,
    this._current,
    this._watchLists,
    this._watchEvents,
    this._watchTransactions,
  );

  final HintStore _hints;
  final CurrentPartnership _current;
  final WatchListsUseCase _watchLists;
  final WatchAllEventsUseCase _watchEvents;
  final WatchTransactionsUseCase _watchTransactions;

  /// The [HintStore] key for [userId].
  static String keyFor(String userId) => 'first_run_onboarding_$userId';

  Future<bool> shouldShow() async {
    final String? userId = _current.userId;
    if (userId == null) return false;
    final String key = keyFor(userId);

    final bool hasData =
        (await _watchLists().first).isNotEmpty ||
        (await _watchTransactions().first).isNotEmpty ||
        (await _watchEvents().first).isNotEmpty;
    // Claiming returns true only the first time, so a second launch (or a
    // concurrent second call) never shows the screen again.
    final bool firstTime = await _hints.claim(key);
    return firstTime && !hasData;
  }
}
