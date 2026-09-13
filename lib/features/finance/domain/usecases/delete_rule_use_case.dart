import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

@injectable
class DeleteRuleUseCase {
  const DeleteRuleUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String ruleId) => _repository.deleteRule(ruleId);
}
