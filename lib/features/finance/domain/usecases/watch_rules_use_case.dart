import 'package:injectable/injectable.dart';

import '../entities/recurring_rule.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchRulesUseCase {
  const WatchRulesUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<List<RecurringRule>> call() => _repository.watchRules();
}
