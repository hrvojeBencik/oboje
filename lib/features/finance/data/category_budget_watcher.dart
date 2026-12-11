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

  bool _started = false;
  String? _attachedPartnershipId;
  DateTime _month = DateTime(0);
  bool _seeded = false;
  Map<String, int?> _previousBudgets = <String, int?>{};

  StreamSubscription<SessionState>? _sessionSub;
  StreamSubscription<_WatcherSnapshot>? _dataSub;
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
    await _detach();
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
    _resubscribe();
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
        unawaited(_attach());
      case SessionSignedOut() || SessionSettingUp() || SessionNeedsProfile():
        unawaited(_detach());
      case SessionLoading() || SessionOffline():
        break;
    }
  }

  Future<void> _attach() async {
    final String? partnershipId = _current.partnershipId;
    if (partnershipId == null || partnershipId == _attachedPartnershipId) {
      return;
    }
    await _detach();
    _attachedPartnershipId = partnershipId;
    final DateTime now = dateOnly(_clock.now());
    _month = DateTime(now.year, now.month);
    _seeded = false;
    _previousBudgets = <String, int?>{};
    _resubscribe();
  }

  void _resubscribe() {
    unawaited(_dataSub?.cancel());
    final DateTime month = _month;
    final String? partnershipId = _attachedPartnershipId;
    if (partnershipId == null) return;
    _dataSub =
        combineLatest(
          _watchCategories(),
          _watchMonth(month),
          (List<Category> c, List<Transaction> t) =>
              (categories: c, transactions: t),
        ).listen(
          (_WatcherSnapshot snapshot) {
            if (month != _month || partnershipId != _attachedPartnershipId) {
              return;
            }
            unawaited(_enqueue(() => _evaluate(snapshot, month)));
          },
          onError: (Object error, StackTrace _) {
            debugPrint('CategoryBudgetWatcher: stream error: $error');
          },
        );
  }

  Future<void> _detach() async {
    _attachedPartnershipId = null;
    _seeded = false;
    _previousBudgets = <String, int?>{};
    await _dataSub?.cancel();
    _dataSub = null;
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
      final bool silent =
          firstEmission || prevLimit == null || limit < prevLimit;
      final String key80 = categoryBudgetAlertKey(c.id, month, 80);
      final String key100 = categoryBudgetAlertKey(c.id, month, 100);

      if (silent) {
        if (crossed80) await _hints.claim(key80);
        if (crossed100) await _hints.claim(key100);
        continue;
      }
      if (!plusAllowed || !alertsOn) continue;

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
