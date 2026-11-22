import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

/// Throws `FinanceFailure('fund_not_empty')` (../finance_failure.dart)
/// when the fund's balance isn't zero, or `FinanceFailure('fund_in_use')`
/// when a recurring rule still references the fund.
@injectable
class DeleteFundUseCase {
  const DeleteFundUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String fundId) async {
    await _repository.deleteFund(fundId);
    Analytics.track(AnalyticsEvent.fundDeleted);
  }
}
