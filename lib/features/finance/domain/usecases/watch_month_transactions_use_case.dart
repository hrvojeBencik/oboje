import 'package:injectable/injectable.dart';

import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchMonthTransactionsUseCase {
  const WatchMonthTransactionsUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<List<Transaction>> call(DateTime month) =>
      _repository.watchTransactionsInMonth(month);
}
