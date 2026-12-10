import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/currency_scope.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/recap/domain/month_recap.dart';
import 'package:oboje_app/features/recap/domain/recap_gate.dart';
import 'package:oboje_app/features/recap/domain/recap_repository.dart';
import 'package:oboje_app/features/recap/presentation/bloc/recap_card_cubit.dart';
import 'package:oboje_app/features/recap/presentation/screens/recap_screen.dart';
import 'package:oboje_app/features/recap/presentation/widgets/recap_home_card.dart';

import '../../shared/widgets/theme_harness.dart';

class _StubRepo implements RecapRepository {
  _StubRepo(this.recap);
  final MonthRecap? recap;

  @override
  Future<MonthRecap?> load(DateTime month) async => recap;
}

MonthRecap _fullRecap({bool solo = false}) => MonthRecap(
  month: DateTime(2026, 11),
  solo: solo,
  dates: 4,
  ticks: const TickedRecap(mine: 8, partner: 12),
  listsCompleted: 2,
  spend: const SpendRecap(
    total: 42000,
    previousTotal: 50000,
    topCategories: [
      CategorySpend(name: 'Groceries', amount: 25000),
      CategorySpend(name: 'Dining', amount: 12000),
    ],
  ),
  goal: const GoalRecap(
    name: 'Lisbon',
    icon: '✈️',
    balance: 180000,
    target: 300000,
    savedThisMonth: 30000,
    reachedThisMonth: false,
  ),
  thanks: solo ? null : const ThanksRecap(fromMe: 3, fromPartner: 5),
  highlight: BusiestWeek(
    start: DateTime(2026, 11, 9),
    end: DateTime(2026, 11, 15),
  ),
  myName: 'Hrvoje',
  partnerName: 'Ana',
);

void main() {
  group('RecapCardCubit', () {
    test('loads pending recap and hides permanently on dismiss', () async {
      final MemoryHintStore hints = MemoryHintStore();
      final CurrentPartnership current = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'me',
          partnerId: 'ana',
          currency: 'EUR',
          user1Id: 'me',
        );
      getIt.registerSingleton<CurrentPartnership>(current);
      addTearDown(getIt.reset);
      final RecapGate gate = RecapGate(
        _StubRepo(_fullRecap()),
        hints,
        current,
        FixedClock(DateTime(2026, 12, 2)),
      );
      final RecapCardCubit cubit = RecapCardCubit(gate);
      addTearDown(cubit.close);

      await cubit.load();
      expect(cubit.state, isNotNull);

      await cubit.dismiss();
      expect(cubit.state, isNull);

      // Reloading does not bring it back.
      await cubit.load();
      expect(cubit.state, isNull);
    });
  });

  group('RecapHomeCard', () {
    testBothThemes('renders couple title and fires open and dismiss', (
      WidgetTester tester,
      Brightness brightness,
    ) async {
      bool opened = false;
      bool dismissed = false;

      await pumpThemed(
        tester,
        RecapHomeCard(
          recap: _fullRecap(),
          onOpen: () => opened = true,
          onDismiss: () => dismissed = true,
        ),
        brightness: brightness,
      );

      expect(find.text('Your November together'), findsOneWidget);
      expect(find.text('See how it went'), findsOneWidget);

      await tester.tap(find.byKey(const Key('recapHomeCard')));
      await tester.pumpAndSettle();
      expect(opened, isTrue);

      await tester.tap(find.byKey(const Key('recapDismissButton')));
      await tester.pumpAndSettle();
      expect(dismissed, isTrue);
    });

    testWidgets('solo user gets "Your November"', (WidgetTester tester) async {
      await pumpThemed(
        tester,
        RecapHomeCard(
          recap: _fullRecap(solo: true),
          onOpen: () {},
          onDismiss: () {},
        ),
        brightness: Brightness.dark,
      );

      expect(find.text('Your November'), findsOneWidget);
    });

    testWidgets('HomeRecapSection tracks recap.opened(card) when tapped', (
      WidgetTester tester,
    ) async {
      final List<AnalyticsRecord> records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
      addTearDown(() => Analytics.debugRecorder = null);

      final MemoryHintStore hints = MemoryHintStore();
      final CurrentPartnership current = CurrentPartnership()
        ..set(
          partnershipId: 'p1',
          userId: 'me',
          partnerId: 'ana',
          currency: 'EUR',
          user1Id: 'me',
        );
      getIt.registerSingleton<CurrentPartnership>(current);
      addTearDown(getIt.reset);
      final RecapCardCubit cubit = RecapCardCubit(
        RecapGate(
          _StubRepo(_fullRecap()),
          hints,
          current,
          FixedClock(DateTime(2026, 12, 2)),
        ),
      );
      addTearDown(cubit.close);
      await cubit.load();

      final _FakeStackRouter router = _FakeStackRouter();

      await pumpThemed(
        tester,
        StackRouterScope(
          controller: router,
          stateHash: 0,
          child: CurrencyScope(
            child: BlocProvider<RecapCardCubit>.value(
              value: cubit,
              child: const HomeRecapSection(),
            ),
          ),
        ),
        brightness: Brightness.dark,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('recapHomeCard')));
      await tester.pumpAndSettle();

      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.recapOpened,
            )
            .props,
        <String, Object?>{'source': 'card'},
      );
    });
  });

  group('RecapScreen', () {
    testWidgets('walks through all populated slides and pops true on Done', (
      WidgetTester tester,
    ) async {
      bool? result;
      await pumpThemed(
        tester,
        Builder(
          builder: (BuildContext context) => ElevatedButton(
            onPressed: () async {
              result = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) =>
                      RecapScreen(recap: _fullRecap(), currency: 'EUR'),
                ),
              );
            },
            child: const Text('Open'),
          ),
        ),
        brightness: Brightness.dark,
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Slide 0: Intro
      expect(find.text('Your November together'), findsOneWidget);
      expect(find.byKey(const Key('recapDoneButton')), findsNothing);

      Future<void> swipeNext() async {
        await tester.drag(
          find.byKey(const Key('recapPageView')),
          const Offset(-600, 0),
        );
        await tester.pumpAndSettle();
      }

      // Slide 1: Dates
      await swipeNext();
      expect(find.text('4'), findsOneWidget);
      expect(find.text('dates on your calendar'), findsOneWidget);

      // Slide 2: Lists
      await swipeNext();
      expect(find.text('20'), findsOneWidget);
      expect(find.text('Hrvoje'), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);

      // Slide 3: Spend
      await swipeNext();
      expect(find.text('€420,00'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('16% less than the month before'), findsOneWidget);

      // Slide 4: Goal
      await swipeNext();
      expect(find.text('Lisbon is at 60%'), findsOneWidget);

      // Slide 5: Thanks
      await swipeNext();
      expect(find.text('8'), findsOneWidget);
      expect(find.text('thank-yous exchanged'), findsOneWidget);

      // Slide 6: Highlight + Done
      await swipeNext();
      expect(find.text('Your busiest week was 9–15 Nov'), findsOneWidget);
      expect(find.byKey(const Key('recapDoneButton')), findsOneWidget);

      await tester.tap(find.byKey(const Key('recapDoneButton')));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('skips empty sections cleanly', (WidgetTester tester) async {
      final MonthRecap minimal = MonthRecap(
        month: DateTime(2026, 11),
        solo: true,
        dates: 1,
      );

      await pumpThemed(
        tester,
        RecapScreen(recap: minimal, currency: 'EUR'),
        brightness: Brightness.light,
        disableAnimations: true,
      );
      await tester.pumpAndSettle();

      expect(find.text('Your November'), findsOneWidget);

      // Next slide is the single data slide (Dates), which is also the last slide.
      await tester.drag(
        find.byKey(const Key('recapPageView')),
        const Offset(-600, 0),
      );
      await tester.pumpAndSettle();

      expect(find.text('1'), findsOneWidget);
      expect(find.text('date on your calendar'), findsOneWidget);
      expect(find.byKey(const Key('recapDoneButton')), findsOneWidget);
    });

    testWidgets(
      'tracks recap.completed once when reaching the last slide, not before',
      (WidgetTester tester) async {
        final List<AnalyticsRecord> records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
        addTearDown(() => Analytics.debugRecorder = null);

        final MonthRecap minimal = MonthRecap(
          month: DateTime(2026, 11),
          solo: true,
          dates: 1,
        );

        await pumpThemed(
          tester,
          RecapScreen(recap: minimal, currency: 'EUR'),
          brightness: Brightness.dark,
          disableAnimations: true,
        );
        await tester.pumpAndSettle();

        // Still on intro slide -> not completed.
        expect(records, isEmpty);

        // Swipe to last slide -> completed once.
        await tester.drag(
          find.byKey(const Key('recapPageView')),
          const Offset(-600, 0),
        );
        await tester.pumpAndSettle();
        expect(records, hasLength(1));
        expect(records.single.type, AnalyticsEvent.recapCompleted);
        expect(records.single.props, isNull);

        // Swiping back and forward again does not emit a second time.
        await tester.drag(
          find.byKey(const Key('recapPageView')),
          const Offset(600, 0),
        );
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(const Key('recapPageView')),
          const Offset(-600, 0),
        );
        await tester.pumpAndSettle();
        expect(records, hasLength(1));
      },
    );
  });
}

class _FakeStackRouter extends Fake implements StackRouter {
  @override
  Future<T?> push<T extends Object?>(
    PageRouteInfo<Object?> route, {
    OnNavigationFailure? onFailure,
  }) async => null;
}
