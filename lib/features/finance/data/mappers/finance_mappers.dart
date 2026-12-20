/// Row ↔ entity mapping for the finance feature, kept out of
/// `DriftFinanceRepository` to keep that file within its line budget.
library;

import '../../../../core/db/app_database.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/entities/transaction.dart' as domain;

/// Extension on [CategoryRow].
extension CategoryRowMapper on CategoryRow {
  Category toEntity() => Category(
    id: id,
    name: name,
    icon: icon,
    color: color,
    kind: kind,
    monthlyBudgetMinor: monthlyBudgetMinor,
  );
}

/// Extension on [FundRow].
extension FundRowMapper on FundRow {
  /// Converts this row to a [Fund], filling `balance` from [balance] (zero
  /// when the fund has no transactions yet and so no entry in the
  /// balances map).
  Fund toEntity([int? balance]) => Fund(
    id: id,
    name: name,
    icon: icon,
    targetAmount: targetAmount,
    deadline: deadline,
    balance: balance ?? 0,
  );
}

/// Extension on [TransactionRow].
extension TransactionRowMapper on TransactionRow {
  domain.Transaction toEntity() => domain.Transaction(
    id: id,
    amount: amount,
    type: type,
    categoryId: categoryId,
    fundId: fundId,
    paidBy: paidBy,
    occurredOn: occurredOn,
    user1ShareBps: user1ShareBps,
    note: note,
    recurringRuleId: recurringRuleId,
    sourceItemId: sourceItemId,
    warrantyUntil: warrantyUntil,
    createdBy: createdBy,
    updatedAt: updatedAt,
  );
}

/// Extension on [RecurringRuleRow].
extension RecurringRuleRowMapper on RecurringRuleRow {
  RecurringRule toEntity() => RecurringRule(
    id: id,
    amount: amount,
    type: type,
    categoryId: categoryId,
    fundId: fundId,
    paidBy: paidBy,
    note: note,
    frequency: frequency,
    nextRunOn: nextRunOn,
    isActive: isActive,
    isSubscription: isSubscription,
  );
}
