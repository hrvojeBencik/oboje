import 'package:injectable/injectable.dart';

import '../repositories/lists_repository.dart';

@injectable
class SetListBudgetUseCase {
  const SetListBudgetUseCase(this._repository);

  final ListsRepository _repository;

  /// Sets the budget (minor units) or clears it with `null`.
  Future<void> call(String listId, int? budgetMinor) =>
      _repository.setBudget(listId, budgetMinor);
}
