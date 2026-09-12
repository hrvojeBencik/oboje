import 'package:injectable/injectable.dart';

import '../entities/fund.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchFundsUseCase {
  const WatchFundsUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<List<Fund>> call() => _repository.watchFunds();
}
