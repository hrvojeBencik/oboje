import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class UpdateFundUseCase {
  const UpdateFundUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(
    String fundId, {
    String? name,
    String? icon,
    int? targetAmount,
    bool clearTargetAmount = false,
    DateTime? deadline,
    bool clearDeadline = false,
  }) async {
    await _repository.updateFund(
      fundId,
      name: name,
      icon: icon,
      targetAmount: targetAmount,
      clearTargetAmount: clearTargetAmount,
      deadline: deadline,
      clearDeadline: clearDeadline,
    );
    Analytics.track(AnalyticsEvent.fundUpdated);
  }
}
