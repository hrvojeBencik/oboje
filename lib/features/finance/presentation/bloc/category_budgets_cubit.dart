import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/date_only.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/util/clock.dart';
import '../../data/combine_latest.dart';
import '../../domain/category_budget.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_month_transactions_use_case.dart';

typedef _BudgetInputs = ({
  List<Category> categories,
  List<Transaction> transactions,
});

/// Drives `CategoryBudgetsCard` on the Money tab: watches budgeted expense
/// categories and this month's spending, emitting them sorted closest to (or
/// over) their limit. Emits empty when Plus is off or no category has a budget.
@injectable
class CategoryBudgetsCubit extends Cubit<List<CategoryBudgetProgress>> {
  CategoryBudgetsCubit(
    this._watchCategories,
    this._watchMonth,
    this._plus,
    this._clock,
  ) : super(const <CategoryBudgetProgress>[]);

  final WatchCategoriesUseCase _watchCategories;
  final WatchMonthTransactionsUseCase _watchMonth;
  final PlusAccess _plus;
  final Clock _clock;

  StreamSubscription<_BudgetInputs>? _sub;
  bool _listeningToPlus = false;
  DateTime _month = DateTime(0);
  _BudgetInputs? _data;

  void start() {
    final DateTime now = dateOnly(_clock.now());
    _month = DateTime(now.year, now.month);
    if (!_listeningToPlus) {
      _listeningToPlus = true;
      _plus.listenable.addListener(_emitBuilt);
    }
    _resubscribe();
  }

  void refreshIfDateChanged() {
    final DateTime now = dateOnly(_clock.now());
    final DateTime current = DateTime(now.year, now.month);
    if (current == _month) return;
    _month = current;
    _data = null;
    _resubscribe();
  }

  void _resubscribe() {
    unawaited(_sub?.cancel());
    final DateTime month = _month;
    _sub =
        combineLatest(
          _watchCategories(),
          _watchMonth(month),
          (List<Category> c, List<Transaction> t) =>
              (categories: c, transactions: t),
        ).listen((_BudgetInputs data) {
          if (month != _month || isClosed) return;
          _data = data;
          _emitBuilt();
        });
  }

  void _emitBuilt() {
    if (isClosed) return;
    if (!_plus.allows(PlusFeature.budgets)) {
      emit(const <CategoryBudgetProgress>[]);
      return;
    }
    final _BudgetInputs? data = _data;
    if (data == null) return;
    final DateTime today = dateOnly(_clock.now());
    if (today.year != _month.year || today.month != _month.month) {
      refreshIfDateChanged();
      return;
    }
    emit(
      computeCategoryBudgets(
        categories: data.categories,
        transactions: data.transactions,
        month: _month,
      ),
    );
  }

  @override
  Future<void> close() async {
    if (_listeningToPlus) {
      _plus.listenable.removeListener(_emitBuilt);
      _listeningToPlus = false;
    }
    await _sub?.cancel();
    return super.close();
  }
}
