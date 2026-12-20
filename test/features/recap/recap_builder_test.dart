import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/recap/domain/month_recap.dart';
import 'package:oboje_app/features/recap/domain/recap_builder.dart';
import 'package:oboje_app/features/recap/domain/recap_gate.dart';
import 'package:oboje_app/features/recap/domain/recap_repository.dart';

class _StubRecapRepository implements RecapRepository {
  _StubRecapRepository(this.recap);
  MonthRecap? recap;
  DateTime? lastRequested;

  @override
  Future<MonthRecap?> load(DateTime month) async {
    lastRequested = month;
    return recap;
  }
}

void main() {
  group('buildMonthRecap', () {
    final DateTime nov = DateTime(2026, 11, 1);

    test('empty month has isEmpty == true and skips all sections', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(month: nov, myId: 'me', solo: false),
      );
      expect(recap.isEmpty, isTrue);
      expect(recap.dates, 0);
      expect(recap.ticks, isNull);
      expect(recap.listsCompleted, 0);
      expect(recap.spend, isNull);
      expect(recap.goal, isNull);
      expect(recap.thanks, isNull);
      expect(recap.highlight, isNull);
    });

    test(
      'computes ticks per partner and preserves total for null checkedBy',
      () {
        final MonthRecap recap = buildMonthRecap(
          RecapInput(
            month: nov,
            myId: 'me',
            solo: false,
            ticks: [
              RecapTick(
                listId: 'l1',
                listName: 'Groceries',
                by: 'me',
                at: DateTime(2026, 11, 2),
              ),
              RecapTick(
                listId: 'l1',
                listName: 'Groceries',
                by: 'ana',
                at: DateTime(2026, 11, 3),
              ),
              RecapTick(
                listId: 'l1',
                listName: 'Groceries',
                by: null,
                at: DateTime(2026, 11, 4),
              ),
            ],
            listsCompleted: 2,
          ),
        );
        expect(recap.isEmpty, isFalse);
        expect(recap.ticks!.mine, 1);
        expect(recap.ticks!.partner, 1);
        expect(recap.ticks!.total, 3);
        expect(recap.listsCompleted, 2);
      },
    );

    test('computes top 3 categories and percent change vs previous month', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(
          month: nov,
          myId: 'me',
          solo: false,
          previousSpend: 20000,
          expenses: [
            RecapExpense(
              at: DateTime(2026, 11, 2),
              amount: 10000,
              categoryName: 'Food',
            ),
            RecapExpense(
              at: DateTime(2026, 11, 4),
              amount: 5000,
              categoryName: 'Rent',
            ),
            RecapExpense(
              at: DateTime(2026, 11, 6),
              amount: 4000,
              categoryName: 'Fun',
            ),
            RecapExpense(
              at: DateTime(2026, 11, 8),
              amount: 4000,
              categoryName: 'Coffee',
            ),
            RecapExpense(
              at: DateTime(2026, 11, 9),
              amount: 1000,
              categoryName: null,
            ),
          ],
        ),
      );
      final SpendRecap spend = recap.spend!;
      expect(spend.total, 24000);
      expect(spend.changePercent, 20);
      expect(spend.topCategories.map((c) => c.name), [
        'Food',
        'Rent',
        'Coffee',
      ]);
      expect(spend.topCategories.map((c) => c.amount), [10000, 5000, 4000]);
    });

    test('changePercent is null when previous month had no spending', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(
          month: nov,
          myId: 'me',
          solo: false,
          previousSpend: 0,
          expenses: [
            RecapExpense(
              at: DateTime(2026, 11, 5),
              amount: 5000,
              categoryName: 'Food',
            ),
          ],
        ),
      );
      expect(recap.spend!.changePercent, isNull);
    });

    test(
      'picks reached goal over larger unreached deposit and sets highlight',
      () {
        final MonthRecap recap = buildMonthRecap(
          RecapInput(
            month: nov,
            myId: 'me',
            solo: false,
            goals: const [
              RecapGoalInput(
                name: 'Car',
                icon: '🚗',
                target: 500000,
                balanceAtStart: 100000,
                balanceAtEnd: 200000,
                depositedInMonth: 100000,
              ),
              RecapGoalInput(
                name: 'Lisbon',
                icon: '✈️',
                target: 100000,
                balanceAtStart: 80000,
                balanceAtEnd: 105000,
                depositedInMonth: 25000,
              ),
            ],
          ),
        );
        expect(recap.goal!.name, 'Lisbon');
        expect(recap.goal!.reachedThisMonth, isTrue);
        expect(recap.goal!.percent, 105);
        expect(recap.highlight, isA<GoalReachedHighlight>());
        expect((recap.highlight! as GoalReachedHighlight).name, 'Lisbon');
      },
    );

    test('chooses busiest week clamped to month boundaries', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(
          month: nov,
          myId: 'me',
          solo: false,
          eventDays: [
            // Week 1: Nov 1 (Sun) -> clamped to Nov 1..1
            DateTime(2026, 11, 1),
            // Week 3: Mon Nov 9 .. Sun Nov 15 (4 events -> wins)
            DateTime(2026, 11, 9),
            DateTime(2026, 11, 10),
            DateTime(2026, 11, 12),
            DateTime(2026, 11, 15),
          ],
        ),
      );
      expect(recap.dates, 5);
      expect(recap.highlight, isA<BusiestWeek>());
      final BusiestWeek bw = recap.highlight! as BusiestWeek;
      expect(bw.start, DateTime(2026, 11, 9));
      expect(bw.end, DateTime(2026, 11, 15));
    });

    test('falls back to top list highlight when activity is in one week', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(
          month: nov,
          myId: 'me',
          solo: false,
          ticks: [
            for (int i = 0; i < 3; i++)
              RecapTick(
                listId: 'l1',
                listName: 'Groceries',
                by: 'me',
                at: DateTime(2026, 11, 10, 9 + i),
              ),
          ],
        ),
      );
      expect(recap.highlight, isA<TopListHighlight>());
      final TopListHighlight top = recap.highlight! as TopListHighlight;
      expect(top.name, 'Groceries');
      expect(top.count, 3);
    });

    test('solo mode omits thanks and partner ticks', () {
      final MonthRecap recap = buildMonthRecap(
        RecapInput(
          month: nov,
          myId: 'me',
          solo: true,
          ticks: [
            RecapTick(
              listId: 'l1',
              listName: 'Home',
              by: 'me',
              at: DateTime(2026, 11, 2),
            ),
          ],
          thanks: [RecapThankInput(fromMe: true, at: DateTime(2026, 11, 3))],
        ),
      );
      expect(recap.solo, isTrue);
      expect(recap.thanks, isNull);
      expect(recap.ticks!.partner, 0);
    });
  });

  group('recapMonthFor and RecapGate', () {
    test('recapMonthFor returns previous month on days 1..7, null on 8+', () {
      expect(recapMonthFor(DateTime(2026, 12, 1)), DateTime(2026, 11));
      expect(recapMonthFor(DateTime(2026, 12, 7, 23, 59)), DateTime(2026, 11));
      expect(recapMonthFor(DateTime(2026, 12, 8)), isNull);
      // Year rollover: Jan 3 -> Dec of previous year.
      expect(recapMonthFor(DateTime(2027, 1, 3)), DateTime(2026, 12));
    });

    test('RecapGate respects window, empty recap, and markSeen', () async {
      final MemoryHintStore hints = MemoryHintStore();
      final CurrentPartnership current = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'me',
          partnerId: 'ana',
          currency: 'EUR',
          user1Id: 'me',
        );
      final MonthRecap nonEmpty = MonthRecap(
        month: DateTime(2026, 11),
        solo: false,
        dates: 2,
      );
      final _StubRecapRepository repo = _StubRecapRepository(nonEmpty);

      // Day 3 -> eligible.
      final RecapGate gate = RecapGate(
        repo,
        hints,
        current,
        FixedClock(DateTime(2026, 12, 3, 10)),
      );
      expect(await gate.pendingRecap(), isNotNull);
      expect(repo.lastRequested, DateTime(2026, 11));

      // After markSeen -> not offered again.
      await gate.markSeen(DateTime(2026, 11));
      expect(await gate.pendingRecap(), isNull);

      // Empty recap -> not offered even on day 2 of a fresh month.
      repo.recap = MonthRecap(month: DateTime(2026, 12), solo: false);
      final RecapGate emptyGate = RecapGate(
        repo,
        hints,
        current,
        FixedClock(DateTime(2027, 1, 2)),
      );
      expect(await emptyGate.pendingRecap(), isNull);

      // Outside first 7 days -> null without calling repo.
      repo.recap = nonEmpty;
      final RecapGate lateGate = RecapGate(
        repo,
        MemoryHintStore(),
        current,
        FixedClock(DateTime(2026, 12, 10)),
      );
      expect(await lateGate.pendingRecap(), isNull);
    });
  });
}
