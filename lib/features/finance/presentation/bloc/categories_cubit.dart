import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../../../core/db/date_only.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/undo_snackbar.dart';
import '../../data/combine_latest.dart';
import '../../domain/category_budget.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/finance_failure.dart';
import '../../domain/usecases/add_category_use_case.dart';
import '../../domain/usecases/delete_category_use_case.dart';
import '../../domain/usecases/rename_category_use_case.dart';
import '../../domain/usecases/set_category_budget_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_month_transactions_use_case.dart';
import 'categories_state.dart';

typedef _CategoriesData = ({
  List<Category> categories,
  List<Transaction> transactions,
});

/// Drives `CategoriesScreen`: the live categories stream, add, rename
/// and delete (refused, without removing the row, when the category is
/// still referenced — see [deleteCategory]).
@injectable
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(
    this._watchCategories,
    this._watchMonth,
    this._addCategory,
    this._renameCategory,
    this._deleteCategory,
    this._setCategoryBudget,
    this._clock,
  ) : super(const CategoriesState.loading());

  final WatchCategoriesUseCase _watchCategories;
  final WatchMonthTransactionsUseCase _watchMonth;
  final AddCategoryUseCase _addCategory;
  final RenameCategoryUseCase _renameCategory;
  final DeleteCategoryUseCase _deleteCategory;
  final SetCategoryBudgetUseCase _setCategoryBudget;
  final Clock _clock;

  /// Delay before "Undo" stops working after a successful delete, same
  /// role as `RecurringCubit.undoDelay`/`ListsCubit.undoDelay`. Unlike
  /// those cubits, the deletion itself already happened by the time this
  /// fires (see [deleteCategory]'s doc comment) — this timer only bounds
  /// how long [undoDelete] can still reverse it.
  static Duration undoDelay = kUndoDelay;

  StreamSubscription<_CategoriesData>? _subscription;
  Timer? _undoTimer;
  Category? _pendingUndo;

  /// Subscribes to the live categories and current-month transactions streams.
  /// Safe to call again; the previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    final DateTime now = dateOnly(_clock.now());
    final DateTime month = DateTime(now.year, now.month);
    _subscription =
        combineLatest(
          _watchCategories(),
          _watchMonth(month),
          (List<Category> c, List<Transaction> t) =>
              (categories: c, transactions: t),
        ).listen(
          (_CategoriesData data) => emit(
            CategoriesState.loaded(
              data.categories,
              spentByCategory: computeCategorySpendMap(
                transactions: data.transactions,
                categories: data.categories,
                month: month,
              ),
            ),
          ),
          onError: (Object _, StackTrace _) =>
              emit(const CategoriesState.error()),
        );
  }

  Future<Category> addCategory({
    required String name,
    required String icon,
    required String color,
    required CategoryKind kind,
  }) => _addCategory(name: name, icon: icon, color: color, kind: kind);

  Future<void> renameCategory(String categoryId, String name) =>
      _renameCategory(categoryId, name);

  /// Deletes [category] (its row's `Dismissible` has already reported
  /// the swipe). Unlike `RecurringCubit.deleteRule`, whether this
  /// succeeds can't be known ahead of the repository round-trip (a
  /// category still referenced by a transaction or recurring rule
  /// throws `FinanceFailure('category_in_use')`), so — unlike the
  /// optimistic-hide-then-commit pattern there — the delete runs
  /// immediately and [undoDelete] reverses it by re-creating an
  /// equivalent category (there's no restore endpoint on the
  /// repository) if called within [undoDelay].
  ///
  /// Returns `true` once deleted, so the row's `Dismissible` keeps it
  /// dismissed and the caller shows an "Undo" SnackBar; `false` when
  /// refused, so the row springs back and the caller shows the
  /// `categoryInUse` SnackBar instead.
  Future<bool> deleteCategory(Category category) async {
    try {
      await _deleteCategory(category.id);
    } on FinanceFailure {
      return false;
    }
    _undoTimer?.cancel();
    _pendingUndo = category;
    _undoTimer = Timer(undoDelay, () => _pendingUndo = null);
    return true;
  }

  /// Re-creates the category deleted by the most recent [deleteCategory]
  /// call, provided [undoDelay] hasn't elapsed since. A no-op otherwise
  /// (mirrors `RecurringCubit.undoDelete`'s guard).
  Future<void> undoDelete() async {
    final Category? pending = _pendingUndo;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingUndo = null;
    final Category restored = await _addCategory(
      name: pending.name,
      icon: pending.icon,
      color: pending.color,
      kind: pending.kind,
    );
    final int? budget = pending.monthlyBudgetMinor;
    if (budget != null) await _setCategoryBudget(restored.id, budget);
  }

  @override
  Future<void> close() async {
    _undoTimer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
