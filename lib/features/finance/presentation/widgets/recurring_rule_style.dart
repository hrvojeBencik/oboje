import '../../../../core/db/converters.dart' show TransactionType;
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';

/// Pure display rules for `RecurringRuleRow` (recurring_rule_row.dart),
/// mirroring `TransactionRowStyle`
/// (transaction_row_style.dart).
extension RecurringRuleStyle on RecurringRule {
  String monogramName(Category? category, Fund? fund) =>
      category?.name ?? fund?.name ?? '';

  /// The row's title: the rule's own note when set, otherwise its
  /// category/fund name.
  String title(Category? category, Fund? fund) {
    if (note != null && note!.isNotEmpty) return note!;
    return monogramName(category, fund);
  }

  int get signedAmount => type == TransactionType.expense ? -amount : amount;

  bool get showSign =>
      type == TransactionType.income || type == TransactionType.fundDeposit;
}
