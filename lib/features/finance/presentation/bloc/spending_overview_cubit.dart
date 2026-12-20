import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/first_name.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/monthly_budget.dart';
import '../../domain/spending_overview.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_month_transactions_use_case.dart';
import 'spending_overview_state.dart';

typedef _Pair = ({List<Transaction> current, List<Transaction> previous});
typedef _Data = ({
  List<Transaction> current,
  List<Transaction> previous,
  List<Category> categories,
});

/// Drives `SpendingOverviewScreen`: the shown month's expenses and the
/// previous month's (for the comparison) as two live bounded queries, plus
/// the categories, folded by the pure `computeSpendingOverview`. The month
/// can go back freely but never past the current month.
@injectable
class SpendingOverviewCubit extends Cubit<SpendingOverviewState> {
  SpendingOverviewCubit(
    this._watchMonth,
    this._watchCategories,
    this._clock,
    this._current,
    this._db,
  ) : super(const SpendingOverviewState.loading());

  final WatchMonthTransactionsUseCase _watchMonth;
  final WatchCategoriesUseCase _watchCategories;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;

  StreamSubscription<_Data>? _subscription;
  DateTime _month = DateTime(0);
  _Data? _data;
  String? _myName;
  String? _partnerName;
  String? _selected;

  /// Starts on [initialMonth] (clamped to the current month), or on the
  /// current month.
  void start({DateTime? initialMonth}) {
    final DateTime current = _currentMonth();
    final DateTime wanted = initialMonth == null
        ? current
        : DateTime(initialMonth.year, initialMonth.month);
    _month = wanted.isAfter(current) ? current : wanted;
    _resubscribe();
    unawaited(_loadNames());
  }

  void previousMonth() => _goTo(DateTime(_month.year, _month.month - 1));

  /// A no-op on the current month.
  void nextMonth() {
    final DateTime next = DateTime(_month.year, _month.month + 1);
    if (next.isAfter(_currentMonth())) return;
    _goTo(next);
  }

  /// Jumps directly to [month] (clamped to the current month). Used when a
  /// bar in the trends chart is tapped.
  void goToMonth(DateTime month) {
    final DateTime current = _currentMonth();
    final DateTime wanted = DateTime(month.year, month.month);
    final DateTime clamped = wanted.isAfter(current) ? current : wanted;
    if (clamped == _month) return;
    _goTo(clamped);
  }

  /// Expands [categoryId]'s expenses, or collapses them when it is already
  /// open. An empty string stands for expenses without a category.
  void toggleCategory(String categoryId) {
    _selected = _selected == categoryId ? null : categoryId;
    _emitBuilt();
  }

  void _goTo(DateTime month) {
    AppHaptics.selection();
    _month = month;
    _selected = null;
    _data = null;
    _resubscribe();
  }

  DateTime _currentMonth() {
    final DateTime now = _clock.now();
    return DateTime(now.year, now.month);
  }

  void _resubscribe() {
    unawaited(_subscription?.cancel());
    final DateTime month = _month;
    _subscription =
        combineLatest(
          combineLatest(
            _watchMonth(month),
            _watchMonth(DateTime(month.year, month.month - 1)),
            (List<Transaction> c, List<Transaction> p) =>
                (current: c, previous: p),
          ),
          _watchCategories(),
          (_Pair t, List<Category> cs) =>
              (current: t.current, previous: t.previous, categories: cs),
        ).listen(
          (_Data data) {
            if (month != _month) return;
            _data = data;
            _emitBuilt();
          },
          onError: (Object _, StackTrace _) =>
              emit(const SpendingOverviewState.error()),
        );
  }

  void _emitBuilt() {
    final _Data? data = _data;
    if (data == null || isClosed) return;
    final Set<String> excluded = excludedSpendingCategoryIds(data.categories);
    final SpendingOverview overview = computeSpendingOverview(
      data.current,
      _month,
      excludedCategoryIds: excluded,
    );
    final SpendingOverview previous = computeSpendingOverview(
      data.previous,
      DateTime(_month.year, _month.month - 1),
      excludedCategoryIds: excluded,
    );
    final bool isUser1 = _current.isUser1;
    emit(
      SpendingOverviewState.loaded(
        month: _month,
        canGoNext: _month.isBefore(_currentMonth()),
        overview: overview,
        comparison: compareSpending(overview, previous),
        categoriesById: {for (final Category c in data.categories) c.id: c},
        myPaid: isUser1 ? overview.paidByUser1 : overview.paidByUser2,
        partnerPaid: isUser1 ? overview.paidByUser2 : overview.paidByUser1,
        sharedPaid: overview.paidShared,
        myName: _myName,
        partnerName: _partnerName,
        selectedCategoryId: _selected,
        today: _clock.now(),
      ),
    );
  }

  Future<void> _loadNames() async {
    final String? userId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? me = userId == null
        ? null
        : await _db.partnershipDao.getProfile(userId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    if (isClosed) return;
    _myName = firstNameOrNull(me?.displayName);
    _partnerName = firstNameOrNull(partner?.displayName);
    _emitBuilt();
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
