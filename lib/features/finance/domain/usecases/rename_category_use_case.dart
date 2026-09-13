import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

@injectable
class RenameCategoryUseCase {
  const RenameCategoryUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String categoryId, String name) =>
      _repository.renameCategory(categoryId, name);
}
