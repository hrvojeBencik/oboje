import 'package:flutter/foundation.dart' show immutable;

/// How a month looked for the couple (or for one person in a solo space).
/// Every section is `null` / zero when the month had nothing for it, and the
/// recap screen skips such sections. Computed locally from Drift; nothing is
/// stored on the server.
@immutable
class MonthRecap {
  const MonthRecap({
    required this.month,
    required this.solo,
    this.dates = 0,
    this.ticks,
    this.listsCompleted = 0,
    this.spend,
    this.goal,
    this.thanks,
    this.highlight,
    this.myName = '',
    this.partnerName = '',
  });

  /// First day of the month, local midnight.
  final DateTime month;

  /// A solo space: "Your November" instead of "Your November together".
  final bool solo;

  /// Calendar events (every occurrence of a repeating one) in the month.
  final int dates;

  final TickedRecap? ticks;

  /// Lists whose last open item was ticked this month.
  final int listsCompleted;

  final SpendRecap? spend;
  final GoalRecap? goal;
  final ThanksRecap? thanks;
  final RecapHighlight? highlight;

  /// First names, for "Ana ticked 12". Empty when unknown.
  final String myName;
  final String partnerName;

  /// This recap with the people's first names filled in.
  MonthRecap withNames({required String me, required String partner}) =>
      MonthRecap(
        month: month,
        solo: solo,
        dates: dates,
        ticks: ticks,
        listsCompleted: listsCompleted,
        spend: spend,
        goal: goal,
        thanks: thanks,
        highlight: highlight,
        myName: me,
        partnerName: partner,
      );

  /// Nothing to tell: the card is not offered and the screen is not opened.
  bool get isEmpty =>
      dates == 0 &&
      ticks == null &&
      listsCompleted == 0 &&
      spend == null &&
      goal == null &&
      thanks == null;
}

/// List items ticked off in the month, by who.
@immutable
class TickedRecap {
  const TickedRecap({
    required this.mine,
    required this.partner,
    int? total,
  }) : total = total ?? (mine + partner);

  final int mine;
  final int partner;

  /// Total items ticked off (may exceed [mine] + [partner] when older items
  /// had no `checkedBy` recorded).
  final int total;
}

/// Shared spending of the month.
@immutable
class SpendRecap {
  const SpendRecap({
    required this.total,
    required this.topCategories,
    this.previousTotal,
  });

  /// Minor units.
  final int total;

  /// At most three, biggest first.
  final List<CategorySpend> topCategories;

  /// The month before's total in minor units, `null` when it had no spending.
  final int? previousTotal;

  /// Change against the month before in whole percent (positive: more spent),
  /// `null` when there is nothing to compare with.
  int? get changePercent {
    final int? previous = previousTotal;
    if (previous == null || previous <= 0) return null;
    return ((total - previous) * 100 / previous).round();
  }
}

@immutable
class CategorySpend {
  const CategorySpend({required this.name, required this.amount});

  final String name;
  final int amount;
}

/// How far the most active savings goal got.
@immutable
class GoalRecap {
  const GoalRecap({
    required this.name,
    required this.icon,
    required this.balance,
    required this.target,
    required this.savedThisMonth,
    required this.reachedThisMonth,
  });

  final String name;
  final String icon;

  /// Minor units, at the end of the month.
  final int balance;
  final int target;

  /// Net deposits during the month (never negative here).
  final int savedThisMonth;
  final bool reachedThisMonth;

  /// Whole percent, can exceed 100.
  int get percent => target <= 0 ? 0 : (balance * 100 / target).floor();
}

/// Thank-yous sent in the month, each way.
@immutable
class ThanksRecap {
  const ThanksRecap({required this.fromMe, required this.fromPartner});

  final int fromMe;
  final int fromPartner;

  int get total => fromMe + fromPartner;
}

/// The one line the recap ends on.
sealed class RecapHighlight {
  const RecapHighlight();
}

/// The week with the most going on; [start] and [end] are inclusive calendar
/// days inside the month.
@immutable
class BusiestWeek extends RecapHighlight {
  const BusiestWeek({required this.start, required this.end});

  final DateTime start;
  final DateTime end;
}

/// A savings goal was reached during the month.
@immutable
class GoalReachedHighlight extends RecapHighlight {
  const GoalReachedHighlight(this.name);

  final String name;
}

/// The list the most items were ticked on.
@immutable
class TopListHighlight extends RecapHighlight {
  const TopListHighlight({required this.name, required this.count});

  final String name;
  final int count;
}
