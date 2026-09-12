import 'package:injectable/injectable.dart';

import '../entities/category.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchCategoriesUseCase {
  const WatchCategoriesUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<List<Category>> call() => _repository.watchCategories();
}
