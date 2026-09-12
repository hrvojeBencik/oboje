import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;

part 'transaction.freezed.dart';

/// A single money movement: an expense, income, or a deposit/withdrawal
/// against a fund. [categoryId] is set for `expense`/`income`; [fundId]
/// for `fundDeposit`/`fundWithdrawal`. [recurringRuleId] is set when this
/// row was materialized from a `RecurringRule` (recurring_rule.dart);
/// [sourceItemId] when it was created from a purchased list item.
@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    required DateTime occurredOn,
    String? note,
    String? recurringRuleId,
    String? sourceItemId,
    required String createdBy,
    required DateTime updatedAt,
  }) = _Transaction;
}
