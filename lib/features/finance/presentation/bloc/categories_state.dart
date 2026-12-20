import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/category.dart';

part 'categories_state.freezed.dart';

/// UI state for `CategoriesCubit` (categories_cubit.dart), backing
/// `CategoriesScreen` (reached from Settings' "Categories" row).
@freezed
sealed class CategoriesState with _$CategoriesState {
  const factory CategoriesState.loading() = CategoriesLoading;

  const factory CategoriesState.loaded(
    List<Category> categories, {
    @Default(<String, int>{}) Map<String, int> spentByCategory,
  }) = CategoriesLoaded;

  const factory CategoriesState.error() = CategoriesError;
}
