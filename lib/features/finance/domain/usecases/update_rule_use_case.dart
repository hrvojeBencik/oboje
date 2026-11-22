import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

@injectable
class UpdateRuleUseCase {
  const UpdateRuleUseCase(this._repository);

  final FinanceRepository _repository;

  Future<void> call(
    String ruleId, {
    int? amount,
    TransactionType? type,
    String? categoryId,
    bool clearCategory = false,
    String? fundId,
    bool clearFund = false,
    Payer? paidBy,
    String? note,
    bool clearNote = false,
    Frequency? frequency,
    DateTime? nextRunOn,
    bool? isSubscription,
  }) async {
    await _repository.updateRule(
      ruleId,
      amount: amount,
      type: type,
      categoryId: categoryId,
      clearCategory: clearCategory,
      fundId: fundId,
      clearFund: clearFund,
      paidBy: paidBy,
      note: note,
      clearNote: clearNote,
      frequency: frequency,
      nextRunOn: nextRunOn,
      isSubscription: isSubscription,
    );
    Analytics.track(AnalyticsEvent.recurringUpdated);
  }
}
