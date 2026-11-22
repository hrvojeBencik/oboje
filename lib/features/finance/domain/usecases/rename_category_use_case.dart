import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class RenameCategoryUseCase {
  const RenameCategoryUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String categoryId, String name) async {
    await _repository.renameCategory(categoryId, name);
    Analytics.track(AnalyticsEvent.categoryRenamed);
  }
}
