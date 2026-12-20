import 'package:injectable/injectable.dart';

import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../entities/transaction.dart';
import '../repositories/finance_repository.dart';
import '../../../../core/analytics/analytics.dart';

/// Records a money movement (spec §5.3, `AddExpense.dc.html`): an
/// expense, income, or a fund deposit/withdrawal. With [repeat] the
/// transaction is also set up as a recurring rule.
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
    DateTime? warrantyUntil,
    Frequency? repeat,
  }) async {
    final Transaction result = repeat == null
        ? await _repository.addTransaction(
            amount: amount,
            type: type,
            categoryId: categoryId,
            fundId: fundId,
            paidBy: paidBy,
            occurredOn: occurredOn,
            user1ShareBps: user1ShareBps,
            note: note,
            sourceItemId: sourceItemId,
            warrantyUntil: warrantyUntil,
          )
        : await _repository.addRecurringTransaction(
            amount: amount,
            type: type,
            categoryId: categoryId,
            fundId: fundId,
            paidBy: paidBy,
            occurredOn: occurredOn,
            note: note,
            sourceItemId: sourceItemId,
            warrantyUntil: warrantyUntil,
            frequency: repeat,
          );
    Analytics.track(
      AnalyticsEvent.transactionAdded,
      props: <String, Object?>{
        'type': type.name,
        'paidBy': paidBy.name,
        'category': categoryId != null,
        'fund': fundId != null,
        'note': note != null && note.isNotEmpty,
        'fromList': sourceItemId != null,
      },
    );
    if (repeat != null) {
      Analytics.track(
        AnalyticsEvent.recurringCreated,
        props: <String, Object?>{
          'type': type.name,
          'frequency': repeat.name,
          'subscription': false,
        },
      );
    }
    return result;
  }
}
