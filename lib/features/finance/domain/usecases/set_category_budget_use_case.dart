import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics.dart';
import '../entities/category.dart';
import '../repositories/finance_repository.dart';

/// Sets or clears (`null`) a category's monthly budget in minor units and
/// records the `budget.category_set` analytics event.
@injectable
class SetCategoryBudgetUseCase {
  const SetCategoryBudgetUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String categoryId, int? monthlyBudgetMinor) async {
    final Category? previous = await _repository.getCategory(categoryId);
    await _repository.setCategoryBudget(categoryId, monthlyBudgetMinor);
    final String action = monthlyBudgetMinor == null
        ? 'cleared'
        : (previous?.monthlyBudgetMinor == null ? 'set' : 'changed');
    Analytics.track(
      AnalyticsEvent.budgetCategorySet,
      props: <String, Object?>{'action': action},
    );
  }
}
