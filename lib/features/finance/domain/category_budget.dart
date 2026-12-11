import '../../../core/db/converters.dart' show CategoryKind, TransactionType;
import '../../../core/db/date_only.dart';
import 'entities/category.dart';
import 'entities/transaction.dart';
import 'monthly_budget.dart';

/// Monthly spending progress for one budgeted expense category.
class CategoryBudgetProgress {
  const CategoryBudgetProgress({
    required this.category,
    required this.limit,
    required this.spent,
  });

  final Category category;
  final int limit;
  final int spent;

  int get remaining => limit - spent;

  /// Strictly over the budget (for "€X over" wording).
  bool get isOver => spent > limit;

  /// At or above 100% of the budget (for red bar colour and 100% alert).
  bool get isAtOrOverLimit => limit > 0 && spent >= limit;

  int get overBy => isOver ? spent - limit : 0;

  /// At least 80% and strictly below 100%.
  bool get isWarning => !isAtOrOverLimit && limit > 0 && spent * 5 >= limit * 4;

  MonthlyBudgetTone get tone => isAtOrOverLimit
      ? MonthlyBudgetTone.over
      : (isWarning ? MonthlyBudgetTone.warning : MonthlyBudgetTone.normal);

  /// Clamped 0..1 progress for bars.
  double get fraction {
    if (limit <= 0) return spent > 0 ? 1 : 0;
    return (spent / limit).clamp(0.0, 1.0);
  }

  /// Unclamped ratio (`spent / limit`) for sorting closest to or over limit.
  double get ratio => limit <= 0 ? 0 : spent / limit;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryBudgetProgress &&
          other.category == category &&
          other.limit == limit &&
          other.spent == spent;

  @override
  int get hashCode => Object.hash(category, limit, spent);
}

/// Computes total expense spend per category id in [month] (half-open local
/// `[first of month, first of next month)`), excluding system categories and
/// optionally [excludingTransactionId]. Matches `computeSpendingOverview`.
Map<String, int> computeCategorySpendMap({
  required Iterable<Transaction> transactions,
  required Iterable<Category> categories,
  required DateTime month,
  String? excludingTransactionId,
}) {
  final DateTime start = DateTime(month.year, month.month);
  final DateTime end = DateTime(month.year, month.month + 1);
  final Set<String> excluded = excludedSpendingCategoryIds(categories);
  final Map<String, int> totals = <String, int>{};

  for (final Transaction t in transactions) {
    if (t.type != TransactionType.expense) continue;
    if (excludingTransactionId != null && t.id == excludingTransactionId) {
      continue;
    }
    final String? id = t.categoryId;
    if (id == null || excluded.contains(id)) continue;
    final DateTime day = dateOnly(t.occurredOn);
    if (day.isBefore(start) || !day.isBefore(end)) continue;
    totals[id] = (totals[id] ?? 0) + t.amount;
  }
  return totals;
}

/// Returns budgeted expense categories with their [month] progress, sorted
/// closest to (or over) their limit first.
List<CategoryBudgetProgress> computeCategoryBudgets({
  required Iterable<Category> categories,
  required Iterable<Transaction> transactions,
  required DateTime month,
}) {
  final Map<String, int> spend = computeCategorySpendMap(
    transactions: transactions,
    categories: categories,
    month: month,
  );
  final List<CategoryBudgetProgress> list = <CategoryBudgetProgress>[
    for (final Category c in categories)
      if (c.kind == CategoryKind.expense &&
          !c.isSystem &&
          c.monthlyBudgetMinor != null &&
          c.monthlyBudgetMinor! > 0)
        CategoryBudgetProgress(
          category: c,
          limit: c.monthlyBudgetMinor!,
          spent: spend[c.id] ?? 0,
        ),
  ];
  list.sort((CategoryBudgetProgress a, CategoryBudgetProgress b) {
    final int byRatio = b.ratio.compareTo(a.ratio);
    if (byRatio != 0) return byRatio;
    final int bySpent = b.spent.compareTo(a.spent);
    if (bySpent != 0) return bySpent;
    return a.category.name.compareTo(b.category.name);
  });
  return list;
}

/// HintStore key for a per-device, per-month category budget alert threshold.
String categoryBudgetAlertKey(
  String categoryId,
  DateTime month,
  int threshold,
) {
  final String mm = month.month.toString().padLeft(2, '0');
  return 'cat_budget_${categoryId}_${month.year}-${mm}_$threshold';
}
