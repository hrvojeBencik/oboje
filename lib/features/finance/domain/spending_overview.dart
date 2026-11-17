import '../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../core/db/date_only.dart';
import 'entities/transaction.dart';

/// One category's slice of a month's spending. [categoryId] is `null` for
/// expenses without a category. [sharePercent] is a whole number; the
/// shares of all slices always add up to exactly 100.
class CategorySpend {
  const CategorySpend({
    required this.categoryId,
    required this.amount,
    required this.sharePercent,
    required this.transactions,
  });

  final String? categoryId;
  final int amount;
  final int sharePercent;

  /// The month's expenses in this category, newest first.
  final List<Transaction> transactions;
}

/// Spending for one calendar month, derived from transactions only.
///
/// Counts expenses; income, fund deposits/withdrawals and settlements are
/// transfers or earnings and never count, nor does any expense filed under
/// an excluded category (the hidden "Settle up" one).
class SpendingOverview {
  const SpendingOverview({
    required this.month,
    required this.total,
    required this.expenseCount,
    required this.categories,
    required this.paidByUser1,
    required this.paidByUser2,
    required this.paidShared,
    required this.byDay,
  });

  /// First day of the month, local midnight.
  final DateTime month;
  final int total;
  final int expenseCount;

  /// Largest first.
  final List<CategorySpend> categories;
  final int paidByUser1;
  final int paidByUser2;
  final int paidShared;

  /// Spend per day; index 0 is the 1st of the month.
  final List<int> byDay;

  bool get isEmpty => expenseCount == 0;
}

/// Aggregates [transactions] into the overview of [month]. Only rows whose
/// date falls in the half-open local range `[first of month, first of next
/// month)` count, so a row on the last day (even at 23:59) belongs to
/// [month] and one at 00:00 on the first of the next month does not.
SpendingOverview computeSpendingOverview(
  Iterable<Transaction> transactions,
  DateTime month, {
  Set<String> excludedCategoryIds = const <String>{},
}) {
  final DateTime start = DateTime(month.year, month.month);
  final DateTime end = DateTime(month.year, month.month + 1);
  final int days = DateTime(month.year, month.month + 1, 0).day;

  final Map<String?, List<Transaction>> byCategory = {};
  final List<int> byDay = List<int>.filled(days, 0);
  int total = 0;
  int count = 0;
  int user1 = 0;
  int user2 = 0;
  int shared = 0;

  for (final Transaction t in transactions) {
    if (t.type != TransactionType.expense) continue;
    if (excludedCategoryIds.contains(t.categoryId)) continue;
    final DateTime day = dateOnly(t.occurredOn);
    if (day.isBefore(start) || !day.isBefore(end)) continue;
    total += t.amount;
    count++;
    byDay[day.day - 1] += t.amount;
    switch (t.paidBy) {
      case Payer.user1:
        user1 += t.amount;
      case Payer.user2:
        user2 += t.amount;
      case Payer.shared:
        shared += t.amount;
    }
    (byCategory[t.categoryId] ??= <Transaction>[]).add(t);
  }

  final List<MapEntry<String?, List<Transaction>>> entries =
      byCategory.entries.toList()..sort((a, b) {
        final int byAmount = _sum(b.value).compareTo(_sum(a.value));
        if (byAmount != 0) return byAmount;
        return (a.key ?? '').compareTo(b.key ?? '');
      });
  final List<int> amounts = [for (final e in entries) _sum(e.value)];
  final List<int> shares = allocatePercents(amounts);

  return SpendingOverview(
    month: start,
    total: total,
    expenseCount: count,
    categories: [
      for (int i = 0; i < entries.length; i++)
        CategorySpend(
          categoryId: entries[i].key,
          amount: amounts[i],
          sharePercent: shares[i],
          transactions: entries[i].value.toList()
            ..sort((a, b) => b.occurredOn.compareTo(a.occurredOn)),
        ),
    ],
    paidByUser1: user1,
    paidByUser2: user2,
    paidShared: shared,
    byDay: byDay,
  );
}

int _sum(List<Transaction> rows) =>
    rows.fold<int>(0, (int s, Transaction t) => s + t.amount);

/// Whole-number percentages of [amounts] that add up to exactly 100 (the
/// largest-remainder method), or all zeros when the total is zero.
List<int> allocatePercents(List<int> amounts) {
  final int total = amounts.fold<int>(0, (int s, int a) => s + a);
  if (total <= 0) return List<int>.filled(amounts.length, 0);
  final List<int> floors = [for (final int a in amounts) a * 100 ~/ total];
  final List<int> remainders = [for (final int a in amounts) a * 100 % total];
  int left = 100 - floors.fold<int>(0, (int s, int f) => s + f);
  final List<int> order = List<int>.generate(amounts.length, (int i) => i)
    ..sort((int a, int b) {
      final int byRemainder = remainders[b].compareTo(remainders[a]);
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });
  for (final int i in order) {
    if (left <= 0) break;
    floors[i]++;
    left--;
  }
  return floors;
}

/// How this month's total compares with the previous month's.
sealed class SpendComparison {
  const SpendComparison();
}

/// There is nothing to compare with (the previous month has no expenses).
class FirstMonth extends SpendComparison {
  const FirstMonth();
}

class SpendLess extends SpendComparison {
  const SpendLess(this.difference);
  final int difference;
}

class SpendMore extends SpendComparison {
  const SpendMore(this.difference);
  final int difference;
}

class SpendSame extends SpendComparison {
  const SpendSame();
}

/// Compares [current] with [previous]; [FirstMonth] when [previous] has no
/// expenses.
SpendComparison compareSpending(
  SpendingOverview current,
  SpendingOverview previous,
) {
  if (previous.isEmpty) return const FirstMonth();
  final int diff = current.total - previous.total;
  if (diff == 0) return const SpendSame();
  return diff < 0 ? SpendLess(-diff) : SpendMore(diff);
}
