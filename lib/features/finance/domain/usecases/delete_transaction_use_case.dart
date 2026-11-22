import 'package:injectable/injectable.dart';

import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class DeleteTransactionUseCase {
  const DeleteTransactionUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(String transactionId) async {
    await _repository.deleteTransaction(transactionId);
    Analytics.track(AnalyticsEvent.transactionDeleted);
  }
}
