import 'package:injectable/injectable.dart';

import '../balance.dart';
import '../repositories/finance_repository.dart';

/// The running balance between the partners, live (see `balance.dart`).
@injectable
class WatchRunningBalanceUseCase {
  const WatchRunningBalanceUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<RunningBalance> call() => _repository.watchRunningBalance();
}
