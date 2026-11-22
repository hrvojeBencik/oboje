import 'package:injectable/injectable.dart';

import '../entities/fund.dart';
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class CreateFundUseCase {
  const CreateFundUseCase(this._repository);

  final FinanceRepository _repository;

  Future<Fund> call({
    required String name,
    required String icon,
    int? targetAmount,
    DateTime? deadline,
  }) async {
    final Fund result = await _repository.createFund(
      name: name,
      icon: icon,
      targetAmount: targetAmount,
      deadline: deadline,
    );
    Analytics.track(
      AnalyticsEvent.fundCreated,
      props: <String, Object?>{
        'target': targetAmount != null,
        'deadline': deadline != null,
      },
    );
    return result;
  }
}
