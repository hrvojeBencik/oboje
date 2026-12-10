import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/db/app_database.dart';
import '../../../../core/db/date_only.dart';
import '../../../../core/prefs/hint_store.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/monthly_budget.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_month_transactions_use_case.dart';
import 'monthly_budget_state.dart';

typedef _MonthData = ({
  List<Transaction> transactions,
  List<Category> categories,
});

/// Drives `MonthlyBudgetCard` on the Money tab: watches the current calendar
/// month's transactions and categories (reusing `computeSpendingOverview` via
/// `computeMonthlyBudget`) alongside the partnership's monthly limit.
///
/// Resets automatically on the 1st of a new month (derived from [Clock.now],
/// nothing stored per month); call [refreshIfDateChanged] on app resume so an
/// overnight rollover updates immediately.
@injectable
class MonthlyBudgetCubit extends Cubit<MonthlyBudgetState> {
  MonthlyBudgetCubit(
    this._watchMonth,
    this._watchCategories,
    this._clock,
    this._current,
    this._db,
    this._hints,
  ) : super(const MonthlyBudgetState.loading());

  final WatchMonthTransactionsUseCase _watchMonth;
  final WatchCategoriesUseCase _watchCategories;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;
  final HintStore _hints;

  StreamSubscription<_MonthData>? _dataSub;
  StreamSubscription<PartnershipRow?>? _partnershipSub;
  bool _listeningToCurrent = false;
  DateTime _month = DateTime(0);
  DateTime _day = DateTime(0);
  _MonthData? _data;
  DateTime? _lastDriftUpdatedAt;

  /// Starts watching the current calendar month's spending and the couple's
  /// monthly limit. Safe to call again; previous subscriptions are cancelled.
  void start() {
    final DateTime now = dateOnly(_clock.now());
    _day = now;
    _month = DateTime(now.year, now.month);
    if (!_listeningToCurrent) {
      _listeningToCurrent = true;
      _current.monthlyBudgetCentsListenable.addListener(_onLimitChanged);
    }
    _resubscribe();
    _watchPartnershipRow();
  }

  /// Re-evaluates the calendar date (e.g. when the app resumes after midnight
  /// or on the 1st of a new month): re-subscribes to the new month on
  /// rollover, or recalculates `daysLeft` / daily hint on a new day.
  void refreshIfDateChanged() {
    final DateTime now = dateOnly(_clock.now());
    if (now == _day) return;
    _day = now;
    final DateTime currentMonth = DateTime(now.year, now.month);
    if (currentMonth != _month) {
      _month = currentMonth;
      _data = null;
      _resubscribe();
      return;
    }
    _emitBuilt();
  }

  void _onLimitChanged() => _emitBuilt();

  void _resubscribe() {
    unawaited(_dataSub?.cancel());
    final DateTime month = _month;
    _dataSub =
        combineLatest(
          _watchMonth(month),
          _watchCategories(),
          (List<Transaction> txns, List<Category> categories) =>
              (transactions: txns, categories: categories),
        ).listen((_MonthData data) {
          if (month != _month || isClosed) return;
          _data = data;
          _emitBuilt();
        });
  }

  /// Watches Drift's mirrored `partnerships` row so changes pulled by
  /// `SyncEngine.pullAll` (e.g. after reconnecting) also propagate into
  /// [CurrentPartnership] and this card.
  void _watchPartnershipRow() {
    unawaited(_partnershipSub?.cancel());
    _partnershipSub = null;
    _lastDriftUpdatedAt = null;
    final String? userId = _current.userId;
    if (userId == null) return;
    _partnershipSub = _db.partnershipDao.watchActiveForUser(userId).listen((
      PartnershipRow? row,
    ) {
      if (row == null || row.id != _current.partnershipId) return;
      // The first row counts too: a limit the partner set while this screen
      // was closed may have been pulled into Drift only.
      if (_lastDriftUpdatedAt == row.updatedAt) return;
      _lastDriftUpdatedAt = row.updatedAt;
      if (row.monthlyBudgetCents != _current.monthlyBudgetCents) {
        _current.updateMonthlyBudgetCents(row.monthlyBudgetCents);
      }
    });
  }

  void _emitBuilt() {
    final _MonthData? data = _data;
    if (data == null || isClosed) return;
    final DateTime today = _clock.now();
    if (today.year != _month.year || today.month != _month.month) {
      // Midnight passed into a new month with the app open: [data] is last
      // month's.
      refreshIfDateChanged();
      return;
    }
    final MonthlyBudget? budget = computeMonthlyBudget(
      limit: _current.monthlyBudgetCents,
      transactions: data.transactions,
      categories: data.categories,
      today: today,
    );
    if (budget == null) {
      emit(const MonthlyBudgetState.empty());
    } else {
      emit(MonthlyBudgetState.active(budget));
      if (budget.isOver) {
        unawaited(_trackExceededOnce(budget.month));
      }
    }
  }

  Future<void> _trackExceededOnce(DateTime month) async {
    final String key =
        'budget_exceeded_${month.year}-${month.month.toString().padLeft(2, '0')}';
    if (await _hints.claim(key)) {
      Analytics.track(AnalyticsEvent.budgetMonthlyExceeded);
    }
  }

  @override
  Future<void> close() async {
    if (_listeningToCurrent) {
      _current.monthlyBudgetCentsListenable.removeListener(_onLimitChanged);
      _listeningToCurrent = false;
    }
    await _dataSub?.cancel();
    await _partnershipSub?.cancel();
    return super.close();
  }
}
