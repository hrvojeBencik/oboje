import '../../../core/db/date_only.dart';
import 'entities/category.dart';
import 'entities/transaction.dart';
import 'spending_overview.dart';

/// Visual severity of a monthly spending budget against its limit.
///
/// [warning] starts at 80% of the limit (inclusive) up to 100% (inclusive);
/// [over] is strictly above the limit.
enum MonthlyBudgetTone { normal, warning, over }

/// Category ids excluded from monthly spending (currently the hidden system
/// "Settle up" category). Shared with `SpendingOverviewCubit` so both screens
/// always count the exact same expenses.
Set<String> excludedSpendingCategoryIds(Iterable<Category> categories) => {
  for (final Category c in categories)
    if (c.isSystem) c.id,
};

/// Monthly spending against the couple's monthly limit, all in minor units.
///
/// Derived purely from the current calendar month's transactions (using
/// [computeSpendingOverview]), so month rollover on the 1st is automatic.
class MonthlyBudget {
  const MonthlyBudget({
    required this.month,
    required this.limit,
    required this.spent,
    required this.daysLeft,
  });

  /// First day of the calendar month, local midnight.
  final DateTime month;

  /// Monthly spending limit in minor units (positive).
  final int limit;

  /// Expenses counted for [month] in minor units.
  final int spent;

  /// Days remaining in [month], inclusive of today (always >= 1).
  final int daysLeft;

  /// Limit minus spent; zero at the limit, negative when over.
  int get remaining => limit - spent;

  bool get isOver => spent > limit;

  /// Amount spent beyond [limit], or 0 when within it.
  int get overBy => isOver ? spent - limit : 0;

  /// True from 80% of [limit] up to and including 100%.
  bool get isWarning => !isOver && limit > 0 && spent * 5 >= limit * 4;

  MonthlyBudgetTone get tone => isOver
      ? MonthlyBudgetTone.over
      : (isWarning ? MonthlyBudgetTone.warning : MonthlyBudgetTone.normal);

  /// Spent share of [limit], clamped to `0..1`.
  double get fraction {
    if (limit <= 0) return spent > 0 ? 1 : 0;
    return (spent / limit).clamp(0.0, 1.0);
  }

  /// Suggested daily budget (`remaining ~/ daysLeft`) in minor units when
  /// money is still left, or `null` when at or over the limit.
  int? get dailyAllowance => remaining > 0 ? remaining ~/ daysLeft : null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyBudget &&
          other.month == month &&
          other.limit == limit &&
          other.spent == spent &&
          other.daysLeft == daysLeft;

  @override
  int get hashCode => Object.hash(month, limit, spent, daysLeft);

  @override
  String toString() =>
      'MonthlyBudget(month: $month, limit: $limit, spent: $spent, '
      'daysLeft: $daysLeft)';
}

/// Computes the current month's [MonthlyBudget] for [today], or `null` when
/// no positive [limit] is set. Reuses [computeSpendingOverview] so the spent
/// total always matches the monthly spending overview.
MonthlyBudget? computeMonthlyBudget({
  required int? limit,
  required Iterable<Transaction> transactions,
  required Iterable<Category> categories,
  required DateTime today,
}) {
  if (limit == null || limit <= 0) return null;
  final DateTime localToday = dateOnly(today);
  final DateTime month = DateTime(localToday.year, localToday.month);
  final int daysInMonth = DateTime(
    localToday.year,
    localToday.month + 1,
    0,
  ).day;
  final int daysLeft = daysInMonth - localToday.day + 1;
  final SpendingOverview overview = computeSpendingOverview(
    transactions,
    month,
    excludedCategoryIds: excludedSpendingCategoryIds(categories),
  );
  return MonthlyBudget(
    month: month,
    limit: limit,
    spent: overview.total,
    daysLeft: daysLeft,
  );
}

/// Total expenses counted in [today]'s calendar month, optionally excluding
/// [excludingTransactionId] (used while editing an existing expense so its
/// stored amount is not double-counted against the amount being typed).
int computeMonthlyBaseSpent({
  required Iterable<Transaction> transactions,
  required Iterable<Category> categories,
  required DateTime today,
  String? excludingTransactionId,
}) {
  final DateTime localToday = dateOnly(today);
  final DateTime month = DateTime(localToday.year, localToday.month);
  final Iterable<Transaction> filtered = excludingTransactionId == null
      ? transactions
      : transactions.where((Transaction t) => t.id != excludingTransactionId);
  return computeSpendingOverview(
    filtered,
    month,
    excludedCategoryIds: excludedSpendingCategoryIds(categories),
  ).total;
}

/// Live budget impact shown under the amount while entering or editing an
/// expense dated in the current calendar month.
class MonthlyBudgetPreview {
  const MonthlyBudgetPreview({
    required this.limit,
    required this.projectedSpent,
    required this.hasTypedAmount,
    this.categoryName,
  });

  final int limit;
  final int projectedSpent;

  /// Whether a positive amount has been entered (switches copy from
  /// "€X left this month" to "€Y left after this" when within the limit).
  final bool hasTypedAmount;

  /// Non-null when this preview reflects the chosen expense category's budget
  /// rather than the couple's overall monthly limit.
  final String? categoryName;

  int get remaining => limit - projectedSpent;

  bool get isOver => projectedSpent > limit;

  int get overBy => isOver ? projectedSpent - limit : 0;

  bool get isWarning => !isOver && limit > 0 && projectedSpent * 5 >= limit * 4;

  MonthlyBudgetTone get tone => isOver
      ? MonthlyBudgetTone.over
      : (isWarning ? MonthlyBudgetTone.warning : MonthlyBudgetTone.normal);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlyBudgetPreview &&
          other.limit == limit &&
          other.projectedSpent == projectedSpent &&
          other.hasTypedAmount == hasTypedAmount &&
          other.categoryName == categoryName;

  @override
  int get hashCode =>
      Object.hash(limit, projectedSpent, hasTypedAmount, categoryName);

  @override
  String toString() =>
      'MonthlyBudgetPreview(limit: $limit, projectedSpent: $projectedSpent, '
      'hasTypedAmount: $hasTypedAmount, categoryName: $categoryName)';
}

/// Computes the live budget preview for an add/edit transaction form, or
/// `null` when it should not be shown (no limit, not an expense, excluded
/// category, [baseSpent] not yet loaded, or [date] outside [today]'s month).
MonthlyBudgetPreview? computeMonthlyBudgetPreview({
  required int? limit,
  required int? baseSpent,
  required int? typedAmount,
  required bool isExpense,
  required DateTime date,
  required DateTime today,
  bool isExcludedCategory = false,
  String? categoryName,
}) {
  if (limit == null || limit <= 0 || baseSpent == null) return null;
  if (!isExpense || isExcludedCategory) return null;
  final DateTime localDate = dateOnly(date);
  final DateTime localToday = dateOnly(today);
  if (localDate.year != localToday.year ||
      localDate.month != localToday.month) {
    return null;
  }
  final int delta = (typedAmount != null && typedAmount > 0) ? typedAmount : 0;
  return MonthlyBudgetPreview(
    limit: limit,
    projectedSpent: baseSpent + delta,
    hasTypedAmount: delta > 0,
    categoryName: categoryName,
  );
}
