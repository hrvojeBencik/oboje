import '../../../core/db/converters.dart' show TransactionType;
import '../../../core/db/date_only.dart';
import '../../calendar/domain/entities/event.dart';
import '../../calendar/domain/event_occurrences.dart';
import '../../finance/domain/entities/category.dart';
import '../../finance/domain/entities/fund.dart';
import '../../finance/domain/entities/recurring_rule.dart';
import '../../finance/domain/entities/transaction.dart';
import '../../finance/domain/fund_goal.dart';
import '../../finance/domain/monthly_budget.dart';
import 'checkin_week.dart';

/// How many titles a check-in section lists before saying "and N more".
const int checkinMaxTitles = 3;

/// A list item reduced to what the check-in needs.
class CheckinItem {
  const CheckinItem({
    required this.text,
    required this.createdBy,
    required this.createdAt,
    required this.isChecked,
    this.checkedAt,
    this.checkedBy,
    this.dueDate,
  });

  final String text;
  final String createdBy;
  final DateTime createdAt;
  final bool isChecked;
  final DateTime? checkedAt;
  final String? checkedBy;
  final DateTime? dueDate;
}

/// Everything the summary is computed from; loaded locally from Drift.
class WeekInputs {
  const WeekInputs({
    this.events = const <Event>[],
    this.items = const <CheckinItem>[],
    this.transactions = const <Transaction>[],
    this.categories = const <Category>[],
    this.funds = const <Fund>[],
    this.rules = const <RecurringRule>[],
    this.myUserId,
    this.partnerUserId,
    this.myName = '',
    this.partnerName = '',
    this.monthlyLimit,
    this.currency = 'EUR',
  });

  final List<Event> events;
  final List<CheckinItem> items;

  /// Must cover the whole current calendar month and the week under review.
  final List<Transaction> transactions;
  final List<Category> categories;
  final List<Fund> funds;
  final List<RecurringRule> rules;
  final String? myUserId;

  /// `null` while the space is solo.
  final String? partnerUserId;
  final String myName;
  final String partnerName;

  /// `partnerships.monthly_budget_cents`, when set.
  final int? monthlyLimit;
  final String currency;
}

/// Spending in the week under review.
class WeekMoney {
  const WeekMoney({
    required this.spent,
    required this.expenseCount,
    this.topCategoryName,
    this.topCategoryAmount = 0,
    this.budget,
  });

  final int spent;
  final int expenseCount;

  /// The category with the most spend, when it is a named one.
  final String? topCategoryName;
  final int topCategoryAmount;

  /// The monthly limit position right now, when a limit is set.
  final MonthlyBudget? budget;
}

/// One savings goal that moved during the week.
class GoalWeek {
  const GoalWeek({
    required this.name,
    required this.icon,
    required this.delta,
    required this.balance,
    required this.target,
    required this.crossed,
  });

  final String name;
  final String icon;

  /// Net saved this week in minor units (deposits minus withdrawals).
  final int delta;
  final int balance;
  final int target;

  /// The goal was reached during this week.
  final bool crossed;

  double get progress => goalProgressClamped(balance: balance, target: target);
  int get percent => goalPercent(balance: balance, target: target);
  bool get reached => goalReached(balance: balance, target: target);
}

class AheadEvent {
  const AheadEvent({
    required this.title,
    required this.start,
    required this.allDay,
  });

  final String title;
  final DateTime start;
  final bool allDay;
}

class AheadPayment {
  const AheadPayment({
    required this.label,
    required this.amount,
    required this.on,
  });

  /// The rule's note or category name; `null` when it has neither.
  final String? label;
  final int amount;
  final DateTime on;
}

class AheadItem {
  const AheadItem({required this.text, required this.due});

  final String text;
  final DateTime due;
}

/// The seven days after the week under review.
class AheadSummary {
  const AheadSummary({
    this.events = const <AheadEvent>[],
    this.payments = const <AheadPayment>[],
    this.items = const <AheadItem>[],
  });

  final List<AheadEvent> events;
  final List<AheadPayment> payments;
  final List<AheadItem> items;

  bool get isEmpty => events.isEmpty && payments.isEmpty && items.isEmpty;
}

/// The computed content of one weekly check-in.
class WeekSummary {
  const WeekSummary({
    required this.week,
    required this.solo,
    required this.currency,
    required this.myName,
    required this.partnerName,
    required this.dateCount,
    required this.dateTitles,
    required this.tickedTotal,
    required this.tickedByMe,
    required this.tickedByPartner,
    required this.itemsAdded,
    required this.money,
    required this.goals,
    required this.ahead,
  });

  final CheckinWeek week;
  final bool solo;
  final String currency;
  final String myName;
  final String partnerName;

  /// Dates (events) that happened this week, and the titles of the first
  /// [checkinMaxTitles].
  final int dateCount;
  final List<String> dateTitles;

  final int tickedTotal;
  final int tickedByMe;
  final int tickedByPartner;
  final int itemsAdded;

  /// `null` when nothing was spent.
  final WeekMoney? money;
  final List<GoalWeek> goals;
  final AheadSummary ahead;

  bool get hasWeekSection => dateCount > 0 || tickedTotal > 0 || itemsAdded > 0;

  /// Nothing happened in the week: no dates, ticks, new items, spend or
  /// goal progress. The flow then shows one friendly line instead of zeros.
  bool get isQuiet => !hasWeekSection && money == null && goals.isEmpty;

  /// The sections the flow shows, in order; empty ones are skipped. The last
  /// is always [CheckinSection.done].
  List<CheckinSection> get sections {
    if (isQuiet) {
      return <CheckinSection>[
        CheckinSection.quiet,
        if (!ahead.isEmpty) CheckinSection.ahead,
        CheckinSection.done,
      ];
    }
    return <CheckinSection>[
      if (hasWeekSection) CheckinSection.week,
      if (money != null) CheckinSection.money,
      if (goals.isNotEmpty) CheckinSection.goals,
      if (!ahead.isEmpty) CheckinSection.ahead,
      CheckinSection.done,
    ];
  }
}

enum CheckinSection { quiet, week, money, goals, ahead, done }

bool _inRange(DateTime day, DateTime from, DateTime to) =>
    !day.isBefore(from) && day.isBefore(to);

/// Builds the summary of the week under review at [now] from [inputs]. Pure:
/// weeks run Monday to Sunday in local time and every day comparison is by
/// local calendar day.
WeekSummary buildWeekSummary(WeekInputs inputs, {required DateTime now}) {
  final CheckinWeek week = CheckinWeek.reviewing(now);
  final DateTime start = week.start;
  final DateTime end = week.end;

  // Dates this week (a partner's personal event is not counted, matching
  // the monthly recap).
  final List<Event> visibleEvents = <Event>[
    for (final Event e in inputs.events)
      if (!e.isPersonal || e.createdBy == inputs.myUserId) e,
  ];
  final List<EventOccurrence> thisWeek = _occurrences(
    visibleEvents,
    start,
    end,
  );

  // List items.
  int tickedByMe = 0;
  int tickedByPartner = 0;
  int ticked = 0;
  int added = 0;
  final List<AheadItem> dueNext = <AheadItem>[];
  for (final CheckinItem item in inputs.items) {
    final DateTime? checkedAt = item.checkedAt;
    if (item.isChecked &&
        checkedAt != null &&
        _inRange(dateOnly(checkedAt.toLocal()), start, end)) {
      ticked++;
      if (item.checkedBy != null && item.checkedBy == inputs.myUserId) {
        tickedByMe++;
      } else if (item.checkedBy != null &&
          item.checkedBy == inputs.partnerUserId) {
        tickedByPartner++;
      }
    }
    if (_inRange(dateOnly(item.createdAt.toLocal()), start, end)) added++;
    final DateTime? due = item.dueDate;
    if (!item.isChecked &&
        due != null &&
        _inRange(dateOnly(due), week.aheadStart, week.aheadEnd)) {
      dueNext.add(AheadItem(text: item.text, due: dateOnly(due)));
    }
  }
  dueNext.sort((AheadItem a, AheadItem b) => a.due.compareTo(b.due));

  // Money.
  final Set<String> excluded = excludedSpendingCategoryIds(inputs.categories);
  int spent = 0;
  int count = 0;
  final Map<String, int> byCategory = <String, int>{};
  for (final Transaction t in inputs.transactions) {
    if (t.type != TransactionType.expense) continue;
    if (excluded.contains(t.categoryId)) continue;
    if (!_inRange(dateOnly(t.occurredOn), start, end)) continue;
    spent += t.amount;
    count++;
    final String? categoryId = t.categoryId;
    if (categoryId != null) {
      byCategory[categoryId] = (byCategory[categoryId] ?? 0) + t.amount;
    }
  }
  WeekMoney? money;
  if (count > 0) {
    final Map<String, Category> categories = <String, Category>{
      for (final Category c in inputs.categories) c.id: c,
    };
    String? topName;
    int topAmount = 0;
    for (final MapEntry<String, int> e in byCategory.entries) {
      final Category? category = categories[e.key];
      if (category == null) continue;
      if (e.value > topAmount ||
          (e.value == topAmount &&
              topName != null &&
              category.name.compareTo(topName) < 0)) {
        topName = category.name;
        topAmount = e.value;
      }
    }
    money = WeekMoney(
      spent: spent,
      expenseCount: count,
      topCategoryName: topName,
      topCategoryAmount: topAmount,
      budget: computeMonthlyBudget(
        limit: inputs.monthlyLimit,
        transactions: inputs.transactions,
        categories: inputs.categories,
        today: now,
      ),
    );
  }

  // Savings goals.
  final List<GoalWeek> goals = <GoalWeek>[];
  for (final Fund fund in inputs.funds) {
    if (!hasGoal(fund)) continue;
    int delta = 0;
    for (final Transaction t in inputs.transactions) {
      if (t.fundId != fund.id) continue;
      if (!_inRange(dateOnly(t.occurredOn), start, end)) continue;
      if (t.type == TransactionType.fundDeposit) delta += t.amount;
      if (t.type == TransactionType.fundWithdrawal) delta -= t.amount;
    }
    if (delta == 0) continue;
    final int target = fund.targetAmount!;
    goals.add(
      GoalWeek(
        name: fund.name,
        icon: fund.icon,
        delta: delta,
        balance: fund.balance,
        target: target,
        crossed: goalCrossed(
          previousBalance: fund.balance - delta,
          balance: fund.balance,
          target: target,
        ),
      ),
    );
  }
  goals.sort((GoalWeek a, GoalWeek b) => b.delta.compareTo(a.delta));

  // Next week.
  final List<AheadEvent> ahead = <AheadEvent>[
    for (final EventOccurrence o in _occurrences(
      visibleEvents,
      week.aheadStart,
      week.aheadEnd,
    ))
      AheadEvent(title: o.event.title, start: o.start, allDay: o.allDay),
  ];
  final Map<String, Category> categoryById = <String, Category>{
    for (final Category c in inputs.categories) c.id: c,
  };
  final List<AheadPayment> payments = <AheadPayment>[];
  for (final RecurringRule rule in inputs.rules) {
    if (!rule.isActive || rule.type != TransactionType.expense) continue;
    final DateTime due = dateOnly(rule.nextRunOn);
    if (!_inRange(due, week.aheadStart, week.aheadEnd)) continue;
    final String note = (rule.note ?? '').trim();
    payments.add(
      AheadPayment(
        label: note.isNotEmpty ? note : categoryById[rule.categoryId]?.name,
        amount: rule.amount,
        on: due,
      ),
    );
  }
  payments.sort((AheadPayment a, AheadPayment b) => a.on.compareTo(b.on));

  return WeekSummary(
    week: week,
    solo: inputs.partnerUserId == null,
    currency: inputs.currency,
    myName: inputs.myName,
    partnerName: inputs.partnerName,
    dateCount: thisWeek.length,
    dateTitles: <String>[
      for (final EventOccurrence o in thisWeek.take(checkinMaxTitles))
        o.event.title,
    ],
    tickedTotal: ticked,
    tickedByMe: tickedByMe,
    tickedByPartner: tickedByPartner,
    itemsAdded: added,
    money: money,
    goals: goals,
    ahead: AheadSummary(events: ahead, payments: payments, items: dueNext),
  );
}

/// Every occurrence starting in `[from, to)`, soonest first; a multi-day
/// event counts once, on the day it starts.
List<EventOccurrence> _occurrences(
  List<Event> events,
  DateTime from,
  DateTime to,
) {
  final List<EventOccurrence> all = <EventOccurrence>[
    for (final Event e in events)
      for (final EventOccurrence o in occurrencesInRange(e, from, to))
        if (_inRange(dateOnly(o.start.toLocal()), from, to)) o,
  ];
  all.sort(
    (EventOccurrence a, EventOccurrence b) => a.start.compareTo(b.start),
  );
  return all;
}
