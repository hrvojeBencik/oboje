import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show CategoryKind;
import '../../domain/entities/category.dart';
import '../../domain/finance_failure.dart';
import '../../domain/usecases/add_category_use_case.dart';
import '../../domain/usecases/delete_category_use_case.dart';
import '../../domain/usecases/rename_category_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import 'categories_state.dart';

/// Drives `CategoriesScreen`: the live categories stream, add, rename
/// and delete (refused, without removing the row, when the category is
/// still referenced — see [deleteCategory]).
@injectable
class CategoriesCubit extends Cubit<CategoriesState> {
  CategoriesCubit(
    this._watchCategories,
    this._addCategory,
    this._renameCategory,
    this._deleteCategory,
  ) : super(const CategoriesState.loading());

  final WatchCategoriesUseCase _watchCategories;
  final AddCategoryUseCase _addCategory;
  final RenameCategoryUseCase _renameCategory;
  final DeleteCategoryUseCase _deleteCategory;

  StreamSubscription<List<Category>>? _subscription;

  /// Subscribes to the live categories stream. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _watchCategories().listen(
      (List<Category> categories) => emit(CategoriesState.loaded(categories)),
      onError: (Object _, StackTrace _) => emit(const CategoriesState.error()),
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

  /// Returns `true` once the category is gone; `false` when it's still
  /// referenced by a transaction (`FinanceFailure('category_in_use')`),
  /// so the swiped row's `Dismissible` can spring back and the caller can
  /// show the `categoryInUse` SnackBar.
  Future<bool> deleteCategory(String categoryId) async {
    try {
      await _deleteCategory(categoryId);
      return true;
    } on FinanceFailure {
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
