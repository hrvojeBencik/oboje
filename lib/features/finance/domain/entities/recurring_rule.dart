import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;

part 'recurring_rule.freezed.dart';

/// A transaction template that materializes into a `Transaction` row on a
/// schedule (see `materializeRecurring` in `../materialize_recurring.dart`).
@freezed
abstract class RecurringRule with _$RecurringRule {
  const factory RecurringRule({
    required String id,
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    String? note,
    required Frequency frequency,
    required DateTime nextRunOn,
    required bool isActive,
    @Default(false) bool isSubscription,
  }) = _RecurringRule;
}
