import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../entities/recurring_rule.dart';
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

/// Creates a recurring rule (spec §4.1) via `RecurringFormSheet`
/// (../../presentation/widgets/recurring_form_sheet.dart).
@injectable
class AddRuleUseCase {
  const AddRuleUseCase(this._repository);

  final FinanceRepository _repository;

  Future<RecurringRule> call({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    String? note,
    required Frequency frequency,
    required DateTime nextRunOn,
    bool isSubscription = false,
  }) async {
    final RecurringRule result = await _repository.addRule(
      amount: amount,
      type: type,
      categoryId: categoryId,
      fundId: fundId,
      paidBy: paidBy,
      note: note,
      frequency: frequency,
      nextRunOn: nextRunOn,
      isSubscription: isSubscription,
    );
    Analytics.track(
      AnalyticsEvent.recurringCreated,
      props: <String, Object?>{
        'type': type.name,
        'frequency': frequency.name,
        'subscription': isSubscription,
      },
    );
    return result;
  }
}
