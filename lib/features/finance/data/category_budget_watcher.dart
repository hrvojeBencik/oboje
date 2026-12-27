import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:injectable/injectable.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/db/converters.dart' show CategoryKind;
import '../../../core/db/date_only.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/notifications/notification_gateway.dart';
import '../../../core/notifications/notification_ids.dart';
import '../../../core/plus/plus_access.dart';
import '../../../core/plus/plus_feature.dart';
import '../../../core/prefs/budget_alert_prefs_store.dart';
import '../../../core/prefs/hint_store.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/sync/initial_pull_signal.dart';
import '../../../core/util/clock.dart';
import '../../session/presentation/bloc/session_cubit.dart';
import '../../session/presentation/bloc/session_state.dart';
import '../domain/category_budget.dart';
import '../domain/entities/category.dart';
import '../domain/entities/transaction.dart';
import '../domain/usecases/watch_categories_use_case.dart';
import '../domain/usecases/watch_month_transactions_use_case.dart';
import 'combine_latest.dart';

typedef _WatcherSnapshot = ({
  List<Category> categories,
  List<Transaction> transactions,
  bool pullDone,
});

/// Watches this month's spending against budgeted expense categories and
/// fires local notifications once per calendar month per device when a
/// category crosses 80% or 100% of its budget.
///
/// Started once from `main.dart` alongside `HomeWidgetSyncService`; detaches
/// and clears state on sign-out. Never asks for notification permission (the
/// category budget sheet and Settings switch do).
@lazySingleton
class CategoryBudgetWatcher with WidgetsBindingObserver {
  CategoryBudgetWatcher(
    this._session,
    this._watchCategories,
    this._watchMonth,
    this._current,
    this._plus,
    this._prefs,
    this._hints,
    this._gateway,
    this._locale,
    this._clock,
    this._pullSignal,
  );

  static const String payload = 'oboje://expenses';

  final SessionCubit _session;
  final WatchCategoriesUseCase _watchCategories;
  final WatchMonthTransactionsUseCase _watchMonth;
  final CurrentPartnership _current;
  final PlusAccess _plus;
  final BudgetAlertPrefsStore _prefs;
  final HintStore _hints;
  final NotificationGateway _gateway;
  final LocaleCubit _locale;
  final Clock _clock;
  final InitialPullSignal _pullSignal;

  bool _started = false;
  String? _attachedPartnershipId;
  DateTime _month = DateTime(0);
  bool _seeded = false;

  /// Whether the partnership's first full pull has finished. Read when a
  /// snapshot arrives (not when it is evaluated) so the order of the two
  /// streams decides, not the queue.
  bool _pullDone = false;
  Map<String, int?> _previousBudgets = <String, int?>{};

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<_WatcherSnapshot>? _dataSub;
  StreamSubscription<bool>? _pullSub;
  Future<void>? _queue;

  /// Subscribes to the session. Idempotent.
  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _sessionSub = _session.stream.listen(_onSession);
    _onSession(_session.state);
  }

  /// Stops watching and clears state.
  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    await _sessionSub?.cancel();
    _sessionSub = null;
    await _enqueue(_detach);
    await _queue;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshIfDateChanged();
    }
  }

  /// Re-subscribes if the calendar month rolled over since attaching.
  void refreshIfDateChanged() {
    if (_attachedPartnershipId == null) return;
    final DateTime now = dateOnly(_clock.now());
    final DateTime currentMonth = DateTime(now.year, now.month);
    if (currentMonth == _month) return;
    _month = currentMonth;
    unawaited(_enqueue(() async => _resubscribe()));
  }

  /// Updates the device switch in Settings, asks for notification permission
  /// when turned on, and records `budget.alerts_toggled`.
  Future<void> setAlertsEnabled(bool enabled) async {
    await _prefs.setEnabled(enabled);
    if (enabled) await _gateway.requestPermission();
    Analytics.track(
      AnalyticsEvent.budgetAlertsToggled,
      props: <String, Object?>{'on': enabled},
    );
  }

  void _onSession(SessionState state) {
    switch (state) {
      case SessionReady() || SessionInvite():
        unawaited(_enqueue(_attach));
      case SessionSignedOut() ||
          SessionSettingUp() ||
          SessionNeedsProfile() ||
          SessionGuestData():
        unawaited(_enqueue(_detach));
      case SessionLoading() || SessionOffline():
        break;
    }
  }

  /// Runs on the serial queue, so it never overlaps a detach or another
  /// attach. Everything is re-checked after each await: the session can end
  /// (clearing the partnership) while an attach is in flight.
  Future<void> _attach() async {
    if (!_started) return;
    final String? partnershipId = _current.partnershipId;
    if (partnershipId == null || partnershipId == _attachedPartnershipId) {
      return;
    }
    await _detach();
    if (!_started || _current.partnershipId != partnershipId) return;
    _attachedPartnershipId = partnershipId;
    final DateTime now = dateOnly(_clock.now());
    _month = DateTime(now.year, now.month);
    // A new space (fresh sign-in, reinstall, joining a partner): everything
    // that is already over a threshold is claimed silently, until its first
    // full pull has finished too.
    _seeded = false;
    _pullDone = false;
    _previousBudgets = <String, int?>{};
    _pullSub = _pullSignal
        .watchDone(partnershipId)
        .listen(
          (bool done) {
            if (partnershipId == _attachedPartnershipId) _pullDone = done;
          },
          onError: (Object error, StackTrace _) {
            debugPrint('CategoryBudgetWatcher: pull signal error: $error');
          },
        );
    _resubscribe();
  }

  void _resubscribe() {
    unawaited(_dataSub?.cancel());
    _dataSub = null;
    final DateTime month = _month;
    final String? partnershipId = _attachedPartnershipId;
    if (!_started ||
        partnershipId == null ||
        _current.partnershipId != partnershipId) {
      return;
    }
    final Stream<_WatcherSnapshot> stream;
    try {
      stream = combineLatest(
        _watchCategories(),
        _watchMonth(month),
        (List<Category> c, List<Transaction> t) =>
            (categories: c, transactions: t, pullDone: _pullDone),
      );
    } on StateError catch (error) {
      // The partnership was cleared between the check and the use case.
      debugPrint('CategoryBudgetWatcher: not attached: $error');
      return;
    }
    _dataSub = stream.listen(
      (_WatcherSnapshot snapshot) {
        if (month != _month || partnershipId != _attachedPartnershipId) {
          return;
        }
        // The flag is read here, at arrival, so a snapshot that reached us
        // before the pull finished stays silent however long it queues.
        final _WatcherSnapshot stamped = (
          categories: snapshot.categories,
          transactions: snapshot.transactions,
          pullDone: _pullDone,
        );
        unawaited(_enqueue(() => _evaluate(stamped, month)));
      },
      onError: (Object error, StackTrace _) {
        debugPrint('CategoryBudgetWatcher: stream error: $error');
      },
    );
  }

  Future<void> _detach() async {
    _attachedPartnershipId = null;
    _seeded = false;
    _pullDone = false;
    _previousBudgets = <String, int?>{};
    final StreamSubscription<_WatcherSnapshot>? data = _dataSub;
    final StreamSubscription<bool>? pull = _pullSub;
    _dataSub = null;
    _pullSub = null;
    await data?.cancel();
    await pull?.cancel();
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final Future<void>? previous = _queue;
    final Future<void> next = previous == null
        ? action()
        : previous.then((_) => action());
    final Future<void> tail = next.catchError((Object _) {});
    _queue = tail;
    unawaited(
      tail.whenComplete(() {
        if (identical(_queue, tail)) _queue = null;
      }),
    );
    return next;
  }

  Future<void> _evaluate(_WatcherSnapshot snapshot, DateTime month) async {
    if (_attachedPartnershipId == null || month != _month) return;
    final DateTime today = dateOnly(_clock.now());
    if (today.year != month.year || today.month != month.month) {
      refreshIfDateChanged();
      return;
    }

    final bool firstEmission = !_seeded;
    final Map<String, int?> previousBudgets = _previousBudgets;
    final Map<String, int?> nextBudgets = <String, int?>{
      for (final Category c in snapshot.categories)
        if (c.kind == CategoryKind.expense && !c.isSystem)
          c.id: c.monthlyBudgetMinor,
    };
    _previousBudgets = nextBudgets;
    _seeded = true;

    final Map<String, int> spentByCategory = computeCategorySpendMap(
      transactions: snapshot.transactions,
      categories: snapshot.categories,
      month: month,
    );
    final bool plusAllowed = _plus.allows(PlusFeature.budgets);
    final bool alertsOn = await _prefs.enabled();
    final AppLocalizations l10n = lookupAppLocalizations(
      currentAppLocale(_locale.state),
    );

    for (final Category c in snapshot.categories) {
      if (c.kind != CategoryKind.expense || c.isSystem) continue;
      final int? limit = c.monthlyBudgetMinor;
      if (limit == null || limit <= 0) continue;

      final int spent = spentByCategory[c.id] ?? 0;
      final bool crossed100 = spent >= limit;
      final bool crossed80 = spent * 5 >= limit * 4;
      if (!crossed80 && !crossed100) continue;

      final int? prevLimit = previousBudgets[c.id];
      // Silent (claimed, no notification): the first look at this space, data
      // still arriving from the first pull, a budget that was just added or
      // lowered, and while alerts are off or Plus is not active, so turning
      // them back on never fires alerts for what was crossed in between.
      final bool silent =
          firstEmission ||
          !snapshot.pullDone ||
          prevLimit == null ||
          limit < prevLimit ||
          !plusAllowed ||
          !alertsOn;
      final String key80 = categoryBudgetAlertKey(c.id, month, 80);
      final String key100 = categoryBudgetAlertKey(c.id, month, 100);

      if (silent) {
        if (crossed80) await _hints.claim(key80);
        if (crossed100) await _hints.claim(key100);
        continue;
      }

      if (crossed100) {
        await _hints.claim(key80);
        if (await _hints.claim(key100)) {
          await _showAlert(
            key: key100,
            title: l10n.categoryBudgetAlertTitle,
            body: l10n.categoryBudgetAlert100(c.name),
            threshold: 100,
          );
        }
      } else if (crossed80) {
        if (await _hints.claim(key80)) {
          await _showAlert(
            key: key80,
            title: l10n.categoryBudgetAlertTitle,
            body: l10n.categoryBudgetAlert80(c.name),
            threshold: 80,
          );
        }
      }
    }
  }

  Future<void> _showAlert({
    required String key,
    required String title,
    required String body,
    required int threshold,
  }) async {
    await _gateway.show(
      id: budgetAlertNotificationId(key),
      title: title,
      body: body,
      payload: payload,
    );
    Analytics.track(
      AnalyticsEvent.budgetCategoryAlert,
      props: <String, Object?>{'threshold': threshold},
    );
  }
}
