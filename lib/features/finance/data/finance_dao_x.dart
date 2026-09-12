import 'package:drift/drift.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/daos/finance_dao.dart';
import '../../../core/db/daos/recurring_rules_dao.dart';

/// Small read-before-write helpers for `FinanceDao` and
/// `RecurringRulesDao`, used only by
/// [DriftFinanceRepository](repositories/drift_finance_repository.dart)
/// and kept out of that file to stay within its line budget.
extension FinanceDaoX on FinanceDao {
  /// The category with [id], or throws a [StateError] if it doesn't exist
  /// or is soft-deleted.
  Future<CategoryRow> requireCategory(String id) async {
    final row = await getCategory(id);
    if (row == null) throw StateError('category not found: $id');
    return row;
  }

  /// The fund with [id], or throws a [StateError] if it doesn't exist or
  /// is soft-deleted.
  Future<FundRow> requireFund(String id) async {
    final row = await getFund(id);
    if (row == null) throw StateError('fund not found: $id');
    return row;
  }

  /// The transaction with [id], or throws a [StateError] if it doesn't
  /// exist or is soft-deleted.
  Future<TransactionRow> requireTransaction(String id) async {
    final row = await getTransaction(id);
    if (row == null) throw StateError('transaction not found: $id');
    return row;
  }
}

/// Small read-before-write helper for `RecurringRulesDao`. See
/// [FinanceDaoX] above.
extension RecurringRulesDaoX on RecurringRulesDao {
  /// The rule with [id], or throws a [StateError] if it doesn't exist or
  /// is soft-deleted.
  Future<RecurringRuleRow> requireRule(String id) async {
    final row = await getRule(id);
    if (row == null) throw StateError('rule not found: $id');
    return row;
  }
}

/// `Value.absent()` (keep the column unchanged) for `null`, `Value(value)`
/// otherwise. Used to build partial update companions from optional
/// method parameters.
Value<T?> optionalValue<T extends Object>(T? value) =>
    value == null ? const Value.absent() : Value(value);
