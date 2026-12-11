import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/util/clock.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/spending_trends.dart';

/// State for [SpendingTrendsCubit].
sealed class SpendingTrendsState {
  const SpendingTrendsState();
}

class SpendingTrendsLoading extends SpendingTrendsState {
  const SpendingTrendsLoading();
}

class SpendingTrendsLoaded extends SpendingTrendsState {
  const SpendingTrendsLoaded(this.trends);

  final SpendingTrends trends;
}

class SpendingTrendsError extends SpendingTrendsState {
  const SpendingTrendsError();
}

typedef _TrendsRaw = ({List<Transaction> expenses, List<Category> categories});

/// Drives the Trends section on `SpendingOverviewScreen`: 6/12-month range
/// toggle, top-5 category filter chips, dashed average comparison, and tap
/// tracking. Fires `trends.viewed` once per overview visit.
@injectable
class SpendingTrendsCubit extends Cubit<SpendingTrendsState> {
  SpendingTrendsCubit(this._repository, this._clock)
    : super(const SpendingTrendsLoading());

  final FinanceRepository _repository;
  final Clock _clock;

  StreamSubscription<_TrendsRaw>? _sub;
  _TrendsRaw? _raw;
  int _rangeMonths = 6;
  String? _selectedCategoryId;
  DateTime? _focusMonth;
  bool _viewedTracked = false;

  void start({DateTime? focusMonth}) {
    _focusMonth = focusMonth == null
        ? _currentMonth()
        : DateTime(focusMonth.year, focusMonth.month);
    _resubscribe();
  }

  void setFocusMonth(DateTime month) {
    final DateTime normalized = DateTime(month.year, month.month);
    if (_focusMonth == normalized) return;
    _focusMonth = normalized;
    _emitBuilt();
  }

  void setRange(int months) {
    if (months != 6 && months != 12) return;
    if (_rangeMonths == months) return;
    _rangeMonths = months;
    Analytics.track(
      AnalyticsEvent.trendsRangeChanged,
      props: <String, Object?>{'range': months},
    );
    _resubscribe();
  }

  void selectCategory(String? categoryId) {
    if (_selectedCategoryId == categoryId) return;
    _selectedCategoryId = categoryId;
    Analytics.track(
      AnalyticsEvent.trendsFiltered,
      props: <String, Object?>{
        'scope': categoryId == null ? 'all' : 'category',
      },
    );
    _emitBuilt();
  }

  void trackMonthTapped() {
    Analytics.track(AnalyticsEvent.trendsMonthTapped);
  }

  DateTime _currentMonth() {
    final DateTime now = _clock.now();
    return DateTime(now.year, now.month);
  }

  void _resubscribe() {
    unawaited(_sub?.cancel());
    final int range = _rangeMonths;
    final DateTime current = _currentMonth();
    final DateTime start = DateTime(current.year, current.month - range + 1);
    final DateTime endExclusive = DateTime(current.year, current.month + 1);

    _sub =
        combineLatest(
          _repository.watchExpensesInRange(
            from: start,
            toExclusive: endExclusive,
          ),
          _repository.watchCategories(),
          (List<Transaction> e, List<Category> c) =>
              (expenses: e, categories: c),
        ).listen(
          (_TrendsRaw raw) {
            if (range != _rangeMonths || isClosed) return;
            _raw = raw;
            _emitBuilt();
          },
          onError: (Object _, StackTrace _) {
            if (!isClosed) emit(const SpendingTrendsError());
          },
        );
  }

  void _emitBuilt() {
    final _TrendsRaw? raw = _raw;
    if (raw == null || isClosed) return;
    final SpendingTrends trends = computeSpendingTrends(
      expenses: raw.expenses,
      categories: raw.categories,
      currentMonth: _currentMonth(),
      rangeMonths: _rangeMonths,
      selectedCategoryId: _selectedCategoryId,
      focusMonth: _focusMonth,
    );
    // If the selected category has no spend in the newly chosen range, keep
    // it only if present in topCategories; otherwise reset to All quietly.
    final bool validFilter =
        _selectedCategoryId == null ||
        trends.topCategories.any(
          (TrendsCategoryOption c) => c.id == _selectedCategoryId,
        );
    final SpendingTrends resolved = validFilter
        ? trends
        : () {
            _selectedCategoryId = null;
            return computeSpendingTrends(
              expenses: raw.expenses,
              categories: raw.categories,
              currentMonth: _currentMonth(),
              rangeMonths: _rangeMonths,
              focusMonth: _focusMonth,
            );
          }();
    if (!_viewedTracked) {
      _viewedTracked = true;
      Analytics.track(
        AnalyticsEvent.trendsViewed,
        props: <String, Object?>{'range': _rangeMonths},
      );
    }
    emit(SpendingTrendsLoaded(resolved));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}
