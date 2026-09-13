import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

/// Throws `FinanceFailure('category_in_use')` (../finance_failure.dart)
/// when any transaction or recurring rule still references the category;
/// `CategoriesCubit`
/// (../../presentation/bloc/categories_cubit.dart) turns that into a
/// SnackBar instead of letting the row disappear.
@injectable
class DeleteCategoryUseCase {
  const DeleteCategoryUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String categoryId) =>
      _repository.deleteCategory(categoryId);
}
