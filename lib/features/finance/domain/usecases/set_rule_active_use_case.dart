import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

/// Toggles a rule's active `Switch` on `RecurringRuleRow`
/// (../../presentation/widgets/recurring_rule_row.dart) without changing
/// any other field.
@injectable
class SetRuleActiveUseCase {
  const SetRuleActiveUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String ruleId, bool isActive) async {
    await _repository.setRuleActive(ruleId, isActive);
    Analytics.track(
      AnalyticsEvent.recurringToggled,
      props: <String, Object?>{'active': isActive},
    );
  }
}
