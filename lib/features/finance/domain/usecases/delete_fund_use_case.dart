import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

/// Throws `FinanceFailure('fund_not_empty')` (../finance_failure.dart)
/// when the fund's balance isn't zero.
@injectable
class DeleteFundUseCase {
  const DeleteFundUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String fundId) => _repository.deleteFund(fundId);
}
