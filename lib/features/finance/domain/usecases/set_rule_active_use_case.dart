import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

/// Toggles a rule's active `Switch` on `RecurringRuleRow`
/// (../../presentation/widgets/recurring_rule_row.dart) without changing
/// any other field.
@injectable
class SetRuleActiveUseCase {
  const SetRuleActiveUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String ruleId, bool isActive) =>
      _repository.setRuleActive(ruleId, isActive);
}
