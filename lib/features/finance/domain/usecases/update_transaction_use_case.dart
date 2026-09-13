import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../repositories/finance_repository.dart';

@injectable
class UpdateTransactionUseCase {
  const UpdateTransactionUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(
    String transactionId, {
    int? amount,
    TransactionType? type,
    String? categoryId,
    bool clearCategory = false,
    String? fundId,
    bool clearFund = false,
    Payer? paidBy,
    DateTime? occurredOn,
    String? note,
    bool clearNote = false,
  }) => _repository.updateTransaction(
    transactionId,
    amount: amount,
    type: type,
    categoryId: categoryId,
    clearCategory: clearCategory,
    fundId: fundId,
    clearFund: clearFund,
    paidBy: paidBy,
    occurredOn: occurredOn,
    note: note,
    clearNote: clearNote,
  );
}
