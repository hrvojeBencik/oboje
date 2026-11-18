import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

@injectable
class CountGoalsUseCase {
  const CountGoalsUseCase(this._repository);

  final FinanceRepository _repository;

  /// How many funds other than [excludingFundId] have a savings goal.
  Future<int> call({String? excludingFundId}) =>
      _repository.countGoals(excludingFundId: excludingFundId);
}
