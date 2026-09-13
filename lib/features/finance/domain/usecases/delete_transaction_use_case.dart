import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';

@injectable
class DeleteTransactionUseCase {
  const DeleteTransactionUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String transactionId) =>
      _repository.deleteTransaction(transactionId);
}
