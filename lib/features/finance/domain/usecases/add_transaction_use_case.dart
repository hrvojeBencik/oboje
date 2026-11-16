import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';

/// Records a money movement (spec §5.3, `AddExpense.dc.html`): an
/// expense, income, or a fund deposit/withdrawal.
@injectable
class AddTransactionUseCase {
  const AddTransactionUseCase(this._repository);

  final FinanceRepository _repository;

  Future<Transaction> call({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    required DateTime occurredOn,
    int user1ShareBps = 5000,
    String? note,
    String? sourceItemId,
  }) => _repository.addTransaction(
    amount: amount,
    type: type,
    categoryId: categoryId,
    fundId: fundId,
    paidBy: paidBy,
    occurredOn: occurredOn,
    user1ShareBps: user1ShareBps,
    note: note,
    sourceItemId: sourceItemId,
  );
}
