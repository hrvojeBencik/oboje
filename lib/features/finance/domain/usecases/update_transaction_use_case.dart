import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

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
    int? user1ShareBps,
    String? note,
    bool clearNote = false,
    DateTime? warrantyUntil,
    bool clearWarranty = false,
  }) async {
    await _repository.updateTransaction(
      transactionId,
      amount: amount,
      type: type,
      categoryId: categoryId,
      clearCategory: clearCategory,
      fundId: fundId,
      clearFund: clearFund,
      paidBy: paidBy,
      occurredOn: occurredOn,
      user1ShareBps: user1ShareBps,
      note: note,
      clearNote: clearNote,
      warrantyUntil: warrantyUntil,
      clearWarranty: clearWarranty,
    );
    Analytics.track(AnalyticsEvent.transactionUpdated);
  }
}
