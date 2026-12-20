import '../../../core/util/calendar_days.dart';
import 'month_recap.dart';

/// One item ticked off during the month.
class RecapTick {
  const RecapTick({
    required this.listId,
    required this.listName,
    required this.by,
    required this.at,
  });

  final String listId;
  final String listName;

  /// The user id that ticked it; `null` for items ticked before that was
  /// recorded (counted for the month, but for neither person).
  final String? by;
  final DateTime at;
}

class RecapExpense {
  const RecapExpense({
    required this.at,
    required this.amount,
    required this.categoryName,
  });

  final DateTime at;
  final int amount;

  /// `null` for an expense without a category.
  final String? categoryName;
}

class RecapGoalInput {
  const RecapGoalInput({
    required this.name,
    required this.icon,
    required this.target,
    required this.balanceAtStart,
    required this.balanceAtEnd,
    required this.depositedInMonth,
  });

  final String name;
  final String icon;
  final int target;
  final int balanceAtStart;
  final int balanceAtEnd;

  /// Deposits minus withdrawals during the month.
  final int depositedInMonth;
}

class RecapThankInput {
  const RecapThankInput({required this.fromMe, required this.at});

  final bool fromMe;
  final DateTime at;
}

/// Everything [buildMonthRecap] needs, already read from the database.
class RecapInput {
  const RecapInput({
    required this.month,
    required this.myId,
    required this.solo,
    this.eventDays = const <DateTime>[],
    this.ticks = const <RecapTick>[],
    this.listsCompleted = 0,
    this.expenses = const <RecapExpense>[],
    this.previousSpend = 0,
    this.goals = const <RecapGoalInput>[],
    this.thanks = const <RecapThankInput>[],
  });

  /// Any day of the month to recap.
  final DateTime month;
  final String myId;
  final bool solo;

  /// The day of each event occurrence in the month.
  final List<DateTime> eventDays;
  final List<RecapTick> ticks;
  final int listsCompleted;
  final List<RecapExpense> expenses;

  /// Spending of the month before, minor units.
  final int previousSpend;
  final List<RecapGoalInput> goals;
  final List<RecapThankInput> thanks;
}

/// A week needs this many things going on to be called the busiest.
const int kBusiestWeekMinimum = 3;

/// A list needs this many ticks to be called the most used.
const int kTopListMinimum = 3;

/// Turns the month's raw facts into a [MonthRecap]: sections with no data are
/// left out, and one highlight is chosen (a reached goal, else the busiest
/// week, else the list ticked most).
MonthRecap buildMonthRecap(RecapInput input) {
  final DateTime first = DateTime(input.month.year, input.month.month);
  final DateTime last = DateTime(input.month.year, input.month.month + 1, 0);

  final int mine = input.ticks.where((t) => t.by == input.myId).length;
  final int partner = input.solo
      ? 0
      : input.ticks.where((t) => t.by != null && t.by != input.myId).length;
  final TickedRecap? ticks = input.ticks.isEmpty
      ? null
      : TickedRecap(mine: mine, partner: partner, total: input.ticks.length);

  final SpendRecap? spend = _spend(input);
  final GoalRecap? goal = _goal(input.goals);

  final int fromMe = input.thanks.where((t) => t.fromMe).length;
  final int fromPartner = input.thanks.length - fromMe;
  final ThanksRecap? thanks = input.solo || input.thanks.isEmpty
      ? null
      : ThanksRecap(fromMe: fromMe, fromPartner: fromPartner);

  RecapHighlight? highlight;
  if (goal != null && goal.reachedThisMonth) {
    highlight = GoalReachedHighlight(goal.name);
  }
  highlight ??= _busiestWeek(input, first, last);
  highlight ??= _topList(input.ticks);

  return MonthRecap(
    month: first,
    solo: input.solo,
    dates: input.eventDays.length,
    ticks: ticks,
    listsCompleted: input.listsCompleted,
    spend: spend,
    goal: goal,
    thanks: thanks,
    highlight: highlight,
  );
}

SpendRecap? _spend(RecapInput input) {
  if (input.expenses.isEmpty) return null;
  final int total = input.expenses.fold(0, (int s, e) => s + e.amount);
  if (total <= 0) return null;
  final Map<String, int> byCategory = <String, int>{};
  for (final RecapExpense e in input.expenses) {
    final String? name = e.categoryName;
    if (name == null || name.isEmpty) continue;
    byCategory[name] = (byCategory[name] ?? 0) + e.amount;
  }
  final List<CategorySpend> top =
      [
        for (final MapEntry<String, int> e in byCategory.entries)
          CategorySpend(name: e.key, amount: e.value),
      ]..sort((a, b) {
        final int byAmount = b.amount.compareTo(a.amount);
        return byAmount != 0 ? byAmount : a.name.compareTo(b.name);
      });
  return SpendRecap(
    total: total,
    topCategories: top.take(3).toList(),
    previousTotal: input.previousSpend > 0 ? input.previousSpend : null,
  );
}

/// The goal with the most saved this month; a goal reached this month wins.
GoalRecap? _goal(List<RecapGoalInput> goals) {
  RecapGoalInput? best;
  bool reached(RecapGoalInput g) =>
      g.balanceAtEnd >= g.target && g.balanceAtStart < g.target;
  for (final RecapGoalInput g in goals) {
    if (g.target <= 0 || g.depositedInMonth <= 0) continue;
    if (best == null) {
      best = g;
      continue;
    }
    final bool gWins = reached(g) && !reached(best);
    final bool bestWins = reached(best) && !reached(g);
    if (gWins || (!bestWins && g.depositedInMonth > best.depositedInMonth)) {
      best = g;
    }
  }
  if (best == null) return null;
  return GoalRecap(
    name: best.name,
    icon: best.icon,
    balance: best.balanceAtEnd,
    target: best.target,
    savedThisMonth: best.depositedInMonth,
    reachedThisMonth: reached(best),
  );
}

/// Monday of the week [day] is in.
DateTime _weekStart(DateTime day) =>
    addCalendarDays(day, -(day.weekday - DateTime.monday));

RecapHighlight? _busiestWeek(RecapInput input, DateTime first, DateTime last) {
  final Map<DateTime, int> perWeek = <DateTime, int>{};
  void count(DateTime at) {
    final DateTime week = _weekStart(DateTime(at.year, at.month, at.day));
    perWeek[week] = (perWeek[week] ?? 0) + 1;
  }

  for (final DateTime d in input.eventDays) {
    count(d.toLocal());
  }
  for (final RecapTick t in input.ticks) {
    count(t.at.toLocal());
  }
  for (final RecapExpense e in input.expenses) {
    count(e.at.toLocal());
  }
  if (!input.solo) {
    for (final RecapThankInput t in input.thanks) {
      count(t.at.toLocal());
    }
  }
  if (perWeek.length < 2) return null;

  DateTime? bestWeek;
  int bestCount = 0;
  for (final MapEntry<DateTime, int> e in perWeek.entries) {
    if (e.value > bestCount ||
        (e.value == bestCount &&
            bestWeek != null &&
            e.key.isBefore(bestWeek))) {
      bestWeek = e.key;
      bestCount = e.value;
    }
  }
  if (bestWeek == null || bestCount < kBusiestWeekMinimum) return null;
  final DateTime start = bestWeek.isBefore(first) ? first : bestWeek;
  final DateTime sunday = addCalendarDays(bestWeek, 6);
  final DateTime end = sunday.isAfter(last) ? last : sunday;
  return BusiestWeek(start: start, end: end);
}

RecapHighlight? _topList(List<RecapTick> ticks) {
  final Map<String, int> counts = <String, int>{};
  final Map<String, String> names = <String, String>{};
  for (final RecapTick t in ticks) {
    counts[t.listId] = (counts[t.listId] ?? 0) + 1;
    names[t.listId] = t.listName;
  }
  String? bestId;
  for (final MapEntry<String, int> e in counts.entries) {
    if (bestId == null || e.value > counts[bestId]!) bestId = e.key;
  }
  if (bestId == null || counts[bestId]! < kTopListMinimum) return null;
  return TopListHighlight(name: names[bestId]!, count: counts[bestId]!);
}
