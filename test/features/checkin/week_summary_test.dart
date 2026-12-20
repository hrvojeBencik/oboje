import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/converters.dart'
    show CategoryKind, Frequency, Payer, RepeatRule, TransactionType;
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/checkin/domain/week_summary.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';

// Sunday 2026-12-06 evening: the week under review is Mon 11-30 .. Sun 12-06,
// "next week" is Mon 12-07 .. Sun 12-13.
final DateTime _now = DateTime(2026, 12, 6, 19);
const String _me = 'me';
const String _partner = 'partner';

Event _event(
  String title,
  DateTime at, {
  bool allDay = false,
  RepeatRule repeat = RepeatRule.never,
  bool isPersonal = false,
  String createdBy = _me,
}) => Event(
  id: title,
  title: title,
  startsAt: at,
  allDay: allDay,
  repeatRule: repeat,
  isPersonal: isPersonal,
  createdBy: createdBy,
  updatedAt: _now,
);

CheckinItem _item(
  String text, {
  DateTime? createdAt,
  bool checked = false,
  DateTime? checkedAt,
  String? checkedBy,
  DateTime? due,
}) => CheckinItem(
  text: text,
  createdBy: _me,
  createdAt: createdAt ?? DateTime(2026, 11, 1),
  isChecked: checked,
  checkedAt: checkedAt,
  checkedBy: checkedBy,
  dueDate: due,
);

Transaction _tx(
  int amount,
  DateTime on, {
  TransactionType type = TransactionType.expense,
  String? category,
  String? fund,
}) => Transaction(
  id: '$amount-$on',
  amount: amount,
  type: type,
  categoryId: category,
  fundId: fund,
  paidBy: Payer.user1,
  occurredOn: on,
  createdBy: _me,
  updatedAt: _now,
);

const Category _food = Category(
  id: 'food',
  name: 'Food',
  icon: 'x',
  color: '#fff',
  kind: CategoryKind.expense,
);
const Category _fun = Category(
  id: 'fun',
  name: 'Fun',
  icon: 'x',
  color: '#fff',
  kind: CategoryKind.expense,
);
const Category _settle = Category(
  id: 'settle',
  name: 'Settle up',
  icon: 'wallet',
  color: '#fff',
  kind: CategoryKind.expense,
);

WeekInputs _inputs({
  List<Event> events = const <Event>[],
  List<CheckinItem> items = const <CheckinItem>[],
  List<Transaction> transactions = const <Transaction>[],
  List<Fund> funds = const <Fund>[],
  List<RecurringRule> rules = const <RecurringRule>[],
  String? partner = _partner,
  int? limit,
}) => WeekInputs(
  events: events,
  items: items,
  transactions: transactions,
  categories: const [_food, _fun, _settle],
  funds: funds,
  rules: rules,
  myUserId: _me,
  partnerUserId: partner,
  myName: 'Ana',
  partnerName: 'Ivan',
  monthlyLimit: limit,
);

void main() {
  test('an empty week is quiet and shows one friendly page then done', () {
    final WeekSummary s = buildWeekSummary(_inputs(), now: _now);
    expect(s.isQuiet, isTrue);
    expect(s.sections, [CheckinSection.quiet, CheckinSection.done]);
    expect(s.money, isNull);
    expect(s.goals, isEmpty);
  });

  test('a quiet week with plans ahead still shows next week', () {
    final WeekSummary s = buildWeekSummary(
      _inputs(events: [_event('Dinner', DateTime(2026, 12, 9, 20))]),
      now: _now,
    );
    expect(s.sections, [
      CheckinSection.quiet,
      CheckinSection.ahead,
      CheckinSection.done,
    ]);
  });

  group('week boundaries', () {
    test(
      'Monday 00:00 starts the week and Sunday 23:59 is its last minute',
      () {
        final WeekSummary s = buildWeekSummary(
          _inputs(
            events: [
              _event('before', DateTime(2026, 11, 29, 23, 59)),
              _event('first', DateTime(2026, 11, 30)),
              _event('last', DateTime(2026, 12, 6, 23, 59)),
              _event('after', DateTime(2026, 12, 7)),
            ],
            items: [
              _item(
                'a',
                checked: true,
                checkedAt: DateTime(2026, 11, 29, 23, 59),
                checkedBy: _me,
              ),
              _item(
                'b',
                checked: true,
                checkedAt: DateTime(2026, 11, 30),
                checkedBy: _me,
              ),
              _item(
                'c',
                checked: true,
                checkedAt: DateTime(2026, 12, 6, 23, 59),
                checkedBy: _partner,
              ),
              _item(
                'd',
                checked: true,
                checkedAt: DateTime(2026, 12, 7),
                checkedBy: _partner,
              ),
            ],
            transactions: [
              _tx(100, DateTime(2026, 11, 29), category: 'food'),
              _tx(200, DateTime(2026, 11, 30), category: 'food'),
              _tx(400, DateTime(2026, 12, 6), category: 'food'),
              _tx(800, DateTime(2026, 12, 7), category: 'food'),
            ],
          ),
          now: _now,
        );
        expect(s.dateTitles, ['first', 'last']);
        expect(s.dateCount, 2);
        expect(s.tickedTotal, 2);
        expect(s.money!.spent, 600);
        expect(s.ahead.events.map((e) => e.title), ['after']);
      },
    );

    test('on Monday the review week is the one that just ended', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          events: [
            _event('sunday', DateTime(2026, 12, 6, 12)),
            _event('monday', DateTime(2026, 12, 7, 12)),
          ],
        ),
        now: DateTime(2026, 12, 7, 9),
      );
      expect(s.week.key, '2026-11-30');
      expect(s.dateTitles, ['sunday']);
      expect(s.ahead.events.map((e) => e.title), ['monday']);
    });

    test('a DST week still counts every day (EU change on 2026-03-29)', () {
      final DateTime sunday = DateTime(2026, 3, 29, 20);
      final WeekSummary s = buildWeekSummary(
        _inputs(
          events: [
            _event('mon', DateTime(2026, 3, 23, 8)),
            _event('sun', DateTime(2026, 3, 29, 22)),
            _event('next', DateTime(2026, 3, 30, 0, 30)),
          ],
          transactions: [
            _tx(100, DateTime(2026, 3, 23)),
            _tx(100, DateTime(2026, 3, 29)),
            _tx(100, DateTime(2026, 3, 30)),
          ],
        ),
        now: sunday,
      );
      expect(s.week.key, '2026-03-23');
      expect(s.dateCount, 2);
      expect(s.money!.spent, 200);
      expect(s.ahead.events.map((e) => e.title), ['next']);
    });
  });

  group('your week', () {
    test('splits ticked items per partner and counts new items', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          items: [
            _item(
              'milk',
              checked: true,
              checkedAt: DateTime(2026, 12, 1),
              checkedBy: _me,
            ),
            _item(
              'eggs',
              checked: true,
              checkedAt: DateTime(2026, 12, 2),
              checkedBy: _me,
            ),
            _item(
              'bread',
              checked: true,
              checkedAt: DateTime(2026, 12, 3),
              checkedBy: _partner,
            ),
            _item(
              'ghost',
              checked: true,
              checkedAt: DateTime(2026, 12, 3),
              checkedBy: 'gone',
            ),
            _item('new1', createdAt: DateTime(2026, 12, 4, 10)),
            _item('new2', createdAt: DateTime(2026, 12, 5, 10)),
          ],
        ),
        now: _now,
      );
      expect(s.tickedTotal, 4);
      expect(s.tickedByMe, 2);
      expect(s.tickedByPartner, 1);
      expect(s.itemsAdded, 2);
      expect(s.hasWeekSection, isTrue);
      expect(s.sections, [CheckinSection.week, CheckinSection.done]);
    });

    test('lists at most three titles but counts every event', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          events: [
            for (int i = 0; i < 5; i++)
              _event('e$i', DateTime(2026, 12, 1 + i, 18)),
          ],
        ),
        now: _now,
      );
      expect(s.dateCount, 5);
      expect(s.dateTitles, ['e0', 'e1', 'e2']);
    });

    test('a repeating event counts once per occurrence in the week', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          events: [
            _event('run', DateTime(2026, 11, 1, 7), repeat: RepeatRule.daily),
          ],
        ),
        now: _now,
      );
      expect(s.dateCount, 7);
    });

    test('solo when there is no partner', () {
      final WeekSummary s = buildWeekSummary(_inputs(partner: null), now: _now);
      expect(s.solo, isTrue);
      expect(buildWeekSummary(_inputs(), now: _now).solo, isFalse);
    });

    test('excludes partner personal events from this week and next week', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          events: [
            _event(
              'Partner dentist',
              DateTime(2026, 12, 2, 10),
              isPersonal: true,
              createdBy: _partner,
            ),
            _event(
              'My run',
              DateTime(2026, 12, 3, 7),
              isPersonal: true,
              createdBy: _me,
            ),
            _event(
              'Shared dinner',
              DateTime(2026, 12, 4, 20),
              isPersonal: false,
              createdBy: _partner,
            ),
            _event(
              'Partner next week',
              DateTime(2026, 12, 9, 10),
              isPersonal: true,
              createdBy: _partner,
            ),
            _event(
              'Shared next week',
              DateTime(2026, 12, 10, 19),
              isPersonal: false,
              createdBy: _partner,
            ),
          ],
        ),
        now: _now,
      );
      expect(s.dateCount, 2);
      expect(s.dateTitles, ['My run', 'Shared dinner']);
      expect(s.ahead.events.map((e) => e.title), ['Shared next week']);
    });
  });

  group('money', () {
    test('sums expenses, ignores income, funds and the Settle up category', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          transactions: [
            _tx(1000, DateTime(2026, 12, 1), category: 'food'),
            _tx(500, DateTime(2026, 12, 2), category: 'food'),
            _tx(700, DateTime(2026, 12, 3), category: 'fun'),
            _tx(9999, DateTime(2026, 12, 3), type: TransactionType.income),
            _tx(
              300,
              DateTime(2026, 12, 3),
              type: TransactionType.fundDeposit,
              fund: 'f',
            ),
            _tx(4000, DateTime(2026, 12, 4), category: 'settle'),
          ],
        ),
        now: _now,
      );
      expect(s.money!.spent, 2200);
      expect(s.money!.expenseCount, 3);
      expect(s.money!.topCategoryName, 'Food');
      expect(s.money!.topCategoryAmount, 1500);
      expect(s.money!.budget, isNull);
    });

    test(
      'top category ties break alphabetically; uncategorised is never top',
      () {
        final WeekSummary s = buildWeekSummary(
          _inputs(
            transactions: [
              _tx(500, DateTime(2026, 12, 1), category: 'fun'),
              _tx(500, DateTime(2026, 12, 2), category: 'food'),
              _tx(5000, DateTime(2026, 12, 3)),
            ],
          ),
          now: _now,
        );
        expect(s.money!.topCategoryName, 'Food');
      },
    );

    test('measures against the monthly limit with the whole month counted', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          limit: 100000,
          transactions: [
            _tx(20000, DateTime(2026, 12, 1), category: 'food'),
            _tx(30000, DateTime(2026, 12, 5), category: 'food'),
            // Spent in November: not part of December's limit.
            _tx(70000, DateTime(2026, 11, 30), category: 'food'),
          ],
        ),
        now: _now,
      );
      final budget = s.money!.budget!;
      expect(budget.spent, 50000);
      expect(budget.remaining, 50000);
      // Dec 6 .. Dec 31 inclusive.
      expect(budget.daysLeft, 26);
      expect(budget.dailyAllowance, 50000 ~/ 26);
      expect(s.money!.spent, 70000 + 20000 + 30000);
    });
  });

  group('goals', () {
    Fund goal(String id, int balance, {int? target = 10000}) => Fund(
      id: id,
      name: 'Trip $id',
      icon: '✈️',
      targetAmount: target,
      balance: balance,
    );

    test('lists goals that moved, with the net amount and crossing', () {
      final WeekSummary s = buildWeekSummary(
        _inputs(
          funds: [
            goal('a', 10000),
            goal('b', 2500),
            goal('c', 5000),
            goal('nogoal', 800, target: null),
          ],
          transactions: [
            _tx(
              1500,
              DateTime(2026, 12, 1),
              type: TransactionType.fundDeposit,
              fund: 'a',
            ),
            _tx(
              500,
              DateTime(2026, 12, 2),
              type: TransactionType.fundDeposit,
              fund: 'b',
            ),
            _tx(
              200,
              DateTime(2026, 12, 3),
              type: TransactionType.fundWithdrawal,
              fund: 'b',
            ),
            _tx(
              800,
              DateTime(2026, 12, 3),
              type: TransactionType.fundDeposit,
              fund: 'nogoal',
            ),
            // c did not move this week.
            _tx(
              900,
              DateTime(2026, 11, 20),
              type: TransactionType.fundDeposit,
              fund: 'c',
            ),
          ],
        ),
        now: _now,
      );
      expect(s.goals.map((g) => g.name), ['Trip a', 'Trip b']);
      expect(s.goals.first.delta, 1500);
      expect(s.goals.first.crossed, isTrue);
      expect(s.goals.first.reached, isTrue);
      expect(s.goals.last.delta, 300);
      expect(s.goals.last.crossed, isFalse);
      expect(s.goals.last.percent, 25);
      expect(s.sections, contains(CheckinSection.goals));
    });
  });

  group('next week', () {
    test(
      'collects events, recurring payments due and items with a due date',
      () {
        final WeekSummary s = buildWeekSummary(
          _inputs(
            events: [
              _event('Dinner', DateTime(2026, 12, 9, 20)),
              _event('Holiday', DateTime(2026, 12, 12), allDay: true),
              _event('Later', DateTime(2026, 12, 14, 9)),
            ],
            items: [
              _item('Pay rent', due: DateTime(2026, 12, 10)),
              _item(
                'Done already',
                due: DateTime(2026, 12, 10),
                checked: true,
                checkedAt: DateTime(2026, 12, 1),
              ),
              _item('Far away', due: DateTime(2026, 12, 20)),
            ],
            rules: [
              RecurringRule(
                id: 'r1',
                amount: 1299,
                type: TransactionType.expense,
                paidBy: Payer.shared,
                note: 'Netflix',
                frequency: Frequency.monthly,
                nextRunOn: DateTime(2026, 12, 8),
                isActive: true,
              ),
              RecurringRule(
                id: 'r2',
                amount: 5000,
                type: TransactionType.expense,
                categoryId: 'food',
                paidBy: Payer.shared,
                frequency: Frequency.weekly,
                nextRunOn: DateTime(2026, 12, 13),
                isActive: true,
              ),
              RecurringRule(
                id: 'r3',
                amount: 700,
                type: TransactionType.expense,
                paidBy: Payer.shared,
                frequency: Frequency.monthly,
                nextRunOn: DateTime(2026, 12, 9),
                isActive: false,
              ),
              RecurringRule(
                id: 'r4',
                amount: 300000,
                type: TransactionType.income,
                paidBy: Payer.shared,
                frequency: Frequency.monthly,
                nextRunOn: DateTime(2026, 12, 9),
                isActive: true,
              ),
              RecurringRule(
                id: 'r5',
                amount: 100,
                type: TransactionType.expense,
                paidBy: Payer.shared,
                frequency: Frequency.monthly,
                nextRunOn: DateTime(2026, 12, 14),
                isActive: true,
              ),
            ],
          ),
          now: _now,
        );
        expect(s.ahead.events.map((e) => e.title), ['Dinner', 'Holiday']);
        expect(s.ahead.payments.map((p) => p.label), ['Netflix', 'Food']);
        expect(s.ahead.items.map((i) => i.text), ['Pay rent']);
        // The ticked "Done already" item makes the week itself non-empty.
        expect(s.sections, [
          CheckinSection.week,
          CheckinSection.ahead,
          CheckinSection.done,
        ]);
      },
    );
  });

  test('a full week shows every section in order and skips empty ones', () {
    final WeekSummary s = buildWeekSummary(
      _inputs(
        events: [
          _event('Dinner', DateTime(2026, 12, 2, 20)),
          _event('Next', DateTime(2026, 12, 8, 20)),
        ],
        transactions: [_tx(100, DateTime(2026, 12, 2), category: 'food')],
      ),
      now: _now,
    );
    expect(s.sections, [
      CheckinSection.week,
      CheckinSection.money,
      CheckinSection.ahead,
      CheckinSection.done,
    ]);
  });
}
