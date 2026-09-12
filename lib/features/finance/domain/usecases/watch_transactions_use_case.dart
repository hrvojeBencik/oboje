import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show Payer;
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';

@injectable
class WatchTransactionsUseCase {
  const WatchTransactionsUseCase(this._repository);

  final FinanceRepository _repository;

  Stream<List<Transaction>> call({
    DateTime? from,
    DateTime? to,
    String? categoryId,
    String? fundId,
    Payer? paidBy,
  }) => _repository.watchTransactions(
    from: from,
    to: to,
    categoryId: categoryId,
    fundId: fundId,
    paidBy: paidBy,
  );
}
