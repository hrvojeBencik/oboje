import 'package:injectable/injectable.dart';

import '../entities/fund.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchFundUseCase {
  const WatchFundUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<Fund?> call(String fundId) => _repository.watchFund(fundId);
}
