import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteRuleUseCase {
  const DeleteRuleUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String ruleId) async {
    await _repository.deleteRule(ruleId);
    Analytics.track(AnalyticsEvent.recurringDeleted);
  }
}
