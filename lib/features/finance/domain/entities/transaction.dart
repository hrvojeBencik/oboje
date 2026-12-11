import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show Payer, TransactionType;

part 'transaction.freezed.dart';

/// A single money movement: an expense, income, or a deposit/withdrawal
/// against a fund. [categoryId] is set for `expense`/`income`; [fundId]
/// for `fundDeposit`/`fundWithdrawal`. [recurringRuleId] is set when this
/// row was materialized from a `RecurringRule` (recurring_rule.dart);
/// [sourceItemId] when it was created from a purchased list item.
/// [user1ShareBps] is user1's share of an expense in basis points
/// (0..10000, 5000 = split in half). 1.1 no longer uses it for a
/// running balance, but keeps it so rows from 1.0 round-trip.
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
    @Default(5000) int user1ShareBps,
    String? note,
    String? recurringRuleId,
    String? sourceItemId,

    /// Last day of the warranty (date-only), `null` for none (Oboje Plus).
    DateTime? warrantyUntil,
    required String createdBy,
    required DateTime updatedAt,
  }) = _Transaction;
}
