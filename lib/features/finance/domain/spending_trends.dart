import '../../../core/db/converters.dart' show TransactionType;
import '../../../core/db/date_only.dart';
import 'entities/category.dart';
import 'entities/transaction.dart';
import 'monthly_budget.dart';

/// One calendar month's spending total (minor units).
class MonthlySpend {
  const MonthlySpend({required this.month, required this.total});

  /// First day of the month at local midnight.
  final DateTime month;
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MonthlySpend && other.month == month && other.total == total;

  @override
  int get hashCode => Object.hash(month, total);
}

/// One category chip option for the trends filter bar.
class TrendsCategoryOption {
  const TrendsCategoryOption({
    required this.id,
    required this.name,
    required this.total,
  });

  final String id;
  final String name;
  final int total;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrendsCategoryOption &&
          other.id == id &&
          other.name == name &&
          other.total == total;

  @override
  int get hashCode => Object.hash(id, name, total);
}

/// How the focused month compares to the N-month average.
enum TrendsComparisonKind { empty, more, less, same }

/// Multi-month spending trends for 6 or 12 months, optionally narrowed to one
/// category.
class SpendingTrends {
  const SpendingTrends({
    required this.rangeMonths,
    required this.months,
    required this.average,
    required this.currentMonth,
    required this.focusMonth,
    required this.focusAmount,
    required this.differenceFromAverage,
    required this.comparisonKind,
    required this.selectedCategoryId,
    required this.topCategories,
  });

  final int rangeMonths;
  final List<MonthlySpend> months;
  final int average;
  final DateTime currentMonth;
  final DateTime focusMonth;
  final int focusAmount;
  final int differenceFromAverage;
  final TrendsComparisonKind comparisonKind;
  final String? selectedCategoryId;

  /// Top 5 expense categories by spend across [months].
  final List<TrendsCategoryOption> topCategories;

  bool get isEmpty => comparisonKind == TrendsComparisonKind.empty;

  int get peak =>
      months.fold<int>(0, (int m, MonthlySpend s) => s.total > m ? s.total : m);
}

/// Computes [SpendingTrends] for the [rangeMonths] calendar months ending at
/// [currentMonth] (inclusive). Excludes non-expense rows and system
/// categories, matching `computeSpendingOverview`.
SpendingTrends computeSpendingTrends({
  required Iterable<Transaction> expenses,
  required Iterable<Category> categories,
  required DateTime currentMonth,
  required int rangeMonths,
  String? selectedCategoryId,
  DateTime? focusMonth,
}) {
  final DateTime endMonth = DateTime(currentMonth.year, currentMonth.month);
  final DateTime startMonth = DateTime(
    endMonth.year,
    endMonth.month - rangeMonths + 1,
  );
  final DateTime endExclusive = DateTime(endMonth.year, endMonth.month + 1);
  final Set<String> excluded = excludedSpendingCategoryIds(categories);
  final Map<String, Category> categoriesById = <String, Category>{
    for (final Category c in categories) c.id: c,
  };

  final Map<String, int> totalsByCategory = <String, int>{};
  final Map<(int, int), int> totalsByMonth = <(int, int), int>{};

  for (final Transaction t in expenses) {
    if (t.type != TransactionType.expense) continue;
    if (excluded.contains(t.categoryId)) continue;
    final DateTime day = dateOnly(t.occurredOn);
    if (day.isBefore(startMonth) || !day.isBefore(endExclusive)) continue;

    final String? catId = t.categoryId;
    if (catId != null && categoriesById.containsKey(catId)) {
      totalsByCategory[catId] = (totalsByCategory[catId] ?? 0) + t.amount;
    }
    if (selectedCategoryId != null && catId != selectedCategoryId) continue;
    final (int, int) key = (day.year, day.month);
    totalsByMonth[key] = (totalsByMonth[key] ?? 0) + t.amount;
  }

  final List<TrendsCategoryOption> top =
      <TrendsCategoryOption>[
        for (final MapEntry<String, int> e in totalsByCategory.entries)
          TrendsCategoryOption(
            id: e.key,
            name: categoriesById[e.key]!.name,
            total: e.value,
          ),
      ]..sort((TrendsCategoryOption a, TrendsCategoryOption b) {
        final int byAmount = b.total.compareTo(a.total);
        return byAmount != 0 ? byAmount : a.name.compareTo(b.name);
      });
  final List<TrendsCategoryOption> topFive = top.take(5).toList();

  final List<MonthlySpend> months = <MonthlySpend>[
    for (int i = 0; i < rangeMonths; i++)
      () {
        final DateTime m = DateTime(startMonth.year, startMonth.month + i);
        return MonthlySpend(
          month: m,
          total: totalsByMonth[(m.year, m.month)] ?? 0,
        );
      }(),
  ];

  final int sum = months.fold<int>(0, (int s, MonthlySpend m) => s + m.total);
  final int average = sum == 0 ? 0 : (sum / rangeMonths).round();

  final DateTime normalizedFocus = focusMonth == null
      ? endMonth
      : DateTime(focusMonth.year, focusMonth.month);
  final bool focusInRange =
      !normalizedFocus.isBefore(startMonth) &&
      !normalizedFocus.isAfter(endMonth);
  final DateTime resolvedFocus = focusInRange ? normalizedFocus : endMonth;
  final int focusAmount =
      totalsByMonth[(resolvedFocus.year, resolvedFocus.month)] ?? 0;

  final int diff = focusAmount - average;
  final TrendsComparisonKind kind = sum == 0
      ? TrendsComparisonKind.empty
      : diff > 0
      ? TrendsComparisonKind.more
      : diff < 0
      ? TrendsComparisonKind.less
      : TrendsComparisonKind.same;

  return SpendingTrends(
    rangeMonths: rangeMonths,
    months: months,
    average: average,
    currentMonth: endMonth,
    focusMonth: resolvedFocus,
    focusAmount: focusAmount,
    differenceFromAverage: diff.abs(),
    comparisonKind: kind,
    selectedCategoryId: selectedCategoryId,
    topCategories: topFive,
  );
}
