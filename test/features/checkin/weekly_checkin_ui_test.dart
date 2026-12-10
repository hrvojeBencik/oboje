import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart'
    show CategoryKind, Frequency, Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/prefs/checkin_prefs_store.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/l10n/locale_cubit.dart';
import 'package:oboje_app/core/testing/fake_locale_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/session/solo_scope.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/checkin/data/weekly_checkin_scheduler.dart';
import 'package:oboje_app/features/checkin/domain/week_inputs_source.dart';
import 'package:oboje_app/features/checkin/domain/week_summary.dart';
import 'package:oboje_app/features/checkin/presentation/bloc/checkin_cubit.dart';
import 'package:oboje_app/features/checkin/presentation/screens/weekly_checkin_screen.dart';
import 'package:oboje_app/features/checkin/presentation/widgets/checkin_flow.dart';
import 'package:oboje_app/features/checkin/presentation/widgets/weekly_checkin_card.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/settings/presentation/widgets/settings_checkin_row.dart';

final DateTime _sunday = DateTime(2026, 12, 6, 10);
final DateTime _monday = DateTime(2026, 12, 7, 10);
final DateTime _wednesday = DateTime(2026, 12, 9, 10);

Widget _app(Widget child, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? AppTheme.dark,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SoloScope(child: child)),
);

void main() {
  late CurrentPartnership current;
  late MemoryCheckinPrefsStore prefs;
  late FakeNotificationGateway gateway;

  void space({String? partner = 'u2'}) => current.set(
    partnershipId: 'p1',
    userId: 'u1',
    partnerId: partner,
    currency: 'EUR',
  );

  WeeklyCheckinScheduler schedulerAt(DateTime now) => WeeklyCheckinScheduler(
    gateway,
    prefs,
    FixedClock(now),
    current,
    LocaleCubit(FakeLocaleStore()),
  );

  setUp(() {
    current = CurrentPartnership();
    prefs = MemoryCheckinPrefsStore();
    gateway = FakeNotificationGateway();
    getIt.registerSingleton<CurrentPartnership>(current);
    space();
  });

  tearDown(() async => getIt.reset());

  group('WeeklyCheckinCard', () {
    Future<void> pumpCard(
      WidgetTester tester,
      DateTime now, {
      bool solo = false,
    }) async {
      if (solo) space(partner: null);
      await tester.pumpWidget(
        _app(
          WeeklyCheckinCard(
            prefs: prefs,
            scheduler: schedulerAt(now),
            clock: FixedClock(now),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows on Sunday and Monday', (tester) async {
      await pumpCard(tester, _sunday);
      expect(find.text('Your week together'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await pumpCard(tester, _monday);
      expect(find.byKey(const Key('weeklyCheckinCard')), findsOneWidget);
    });

    testWidgets('is hidden in midweek', (tester) async {
      await pumpCard(tester, _wednesday);
      expect(find.byKey(const Key('weeklyCheckinCard')), findsNothing);
    });

    testWidgets('is hidden once the week is finished', (tester) async {
      prefs.doneWeek = '2026-11-30';
      await pumpCard(tester, _sunday);
      expect(find.byKey(const Key('weeklyCheckinCard')), findsNothing);
    });

    testWidgets('a finished week from before does not hide this one', (
      tester,
    ) async {
      prefs.doneWeek = '2026-11-23';
      await pumpCard(tester, _sunday);
      expect(find.byKey(const Key('weeklyCheckinCard')), findsOneWidget);
    });

    testWidgets('uses solo wording on its own', (tester) async {
      await pumpCard(tester, _sunday, solo: true);
      expect(find.text('Your week'), findsOneWidget);
      expect(find.text('Your week together'), findsNothing);
    });

    testWidgets('the close mark hides it and remembers the week', (
      tester,
    ) async {
      await pumpCard(tester, _sunday);
      await tester.tap(find.byKey(const Key('weeklyCheckinDismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weeklyCheckinCard')), findsNothing);
      expect(prefs.doneWeek, '2026-11-30');
    });

    testWidgets('swiping it away hides it and remembers the week', (
      tester,
    ) async {
      await pumpCard(tester, _sunday);
      await tester.drag(
        find.byKey(const Key('weeklyCheckinCard')),
        const Offset(800, 0),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weeklyCheckinCard')), findsNothing);
      expect(prefs.doneWeek, '2026-11-30');
    });

    testWidgets('hides itself when the check-in is finished elsewhere', (
      tester,
    ) async {
      final WeeklyCheckinScheduler scheduler = schedulerAt(_sunday);
      await tester.pumpWidget(
        _app(
          WeeklyCheckinCard(
            prefs: prefs,
            scheduler: scheduler,
            clock: FixedClock(_sunday),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weeklyCheckinCard')), findsOneWidget);

      await tester.runAsync(() => scheduler.weekDone('2026-11-30'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('weeklyCheckinCard')), findsNothing);
    });

    testWidgets(
      'tracks checkin.card_shown once per week, checkin.opened(card), and checkin.dismissed',
      (tester) async {
        final List<AnalyticsRecord> records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
        addTearDown(() => Analytics.debugRecorder = null);

        final MemoryHintStore hints = MemoryHintStore();
        final _MockStackRouter router = _MockStackRouter();
        registerFallbackValue(const PageRouteInfo<void>('fallback'));
        when(() => router.push<Object?>(any())).thenAnswer((_) async => null);

        Widget buildCard() => StackRouterScope(
          controller: router,
          stateHash: 0,
          child: _app(
            WeeklyCheckinCard(
              prefs: prefs,
              scheduler: schedulerAt(_sunday),
              clock: FixedClock(_sunday),
              hints: hints,
            ),
          ),
        );

        await tester.pumpWidget(buildCard());
        await tester.pumpAndSettle();
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinCardShown,
          ),
          hasLength(1),
        );
        expect(await hints.isClaimed('checkin_card_shown_2026-11-30'), isTrue);

        // Showing again in the same week does not emit checkin.card_shown again.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(buildCard());
        await tester.pumpAndSettle();
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinCardShown,
          ),
          hasLength(1),
        );

        // Opening from the card tracks checkin.opened(source: card).
        await tester.tap(find.byKey(const Key('weeklyCheckinStart')));
        await tester.pumpAndSettle();
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinOpened,
              )
              .props,
          <String, Object?>{'source': 'card'},
        );

        // Dismissing via close mark tracks checkin.dismissed.
        await tester.tap(find.byKey(const Key('weeklyCheckinDismiss')));
        await tester.pumpAndSettle();
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.checkinDismissed,
          ),
          hasLength(1),
        );
      },
    );
  });

  group('CheckinFlow', () {
    const Category food = Category(
      id: 'food',
      name: 'Food',
      icon: 'x',
      color: '#fff',
      kind: CategoryKind.expense,
    );

    WeekSummary summary({
      bool full = true,
      int? limit = 100000,
      String? partner = 'u2',
    }) => buildWeekSummary(
      full
          ? WeekInputs(
              events: [
                Event(
                  id: 'e1',
                  title: 'Dinner at Marta',
                  startsAt: DateTime(2026, 12, 2, 20),
                  createdBy: 'u1',
                  updatedAt: _sunday,
                ),
                Event(
                  id: 'e2',
                  title: 'Cinema',
                  startsAt: DateTime(2026, 12, 8, 20),
                  createdBy: 'u1',
                  updatedAt: _sunday,
                ),
              ],
              items: [
                CheckinItem(
                  text: 'Milk',
                  createdBy: 'u1',
                  createdAt: DateTime(2026, 12, 1),
                  isChecked: true,
                  checkedAt: DateTime(2026, 12, 2),
                  checkedBy: 'u1',
                ),
                CheckinItem(
                  text: 'Eggs',
                  createdBy: 'u2',
                  createdAt: DateTime(2026, 12, 1),
                  isChecked: true,
                  checkedAt: DateTime(2026, 12, 3),
                  checkedBy: 'u2',
                ),
              ],
              transactions: [
                Transaction(
                  id: 't1',
                  amount: 4250,
                  type: TransactionType.expense,
                  categoryId: 'food',
                  paidBy: Payer.user1,
                  occurredOn: DateTime(2026, 12, 3),
                  createdBy: 'u1',
                  updatedAt: _sunday,
                ),
                Transaction(
                  id: 't2',
                  amount: 1500,
                  type: TransactionType.fundDeposit,
                  fundId: 'f1',
                  paidBy: Payer.user1,
                  occurredOn: DateTime(2026, 12, 4),
                  createdBy: 'u1',
                  updatedAt: _sunday,
                ),
              ],
              categories: const [food],
              funds: const [
                Fund(
                  id: 'f1',
                  name: 'Lisbon trip',
                  icon: '✈️',
                  targetAmount: 100000,
                  balance: 25000,
                ),
              ],
              myUserId: 'u1',
              partnerUserId: partner,
              partnerName: 'Ivan',
              monthlyLimit: limit,
            )
          : const WeekInputs(),
      now: _sunday,
    );

    Future<void> pumpFlow(
      WidgetTester tester,
      WeekSummary s, {
      VoidCallback? onFinished,
      ThemeData? theme,
    }) async {
      await tester.pumpWidget(
        _app(
          CheckinFlow(summary: s, onFinished: onFinished ?? () {}),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('checkinNext')));
      await tester.pumpAndSettle();
    }

    testWidgets('walks week, money, goals, next week and done', (tester) async {
      int finished = 0;
      await pumpFlow(tester, summary(), onFinished: () => finished++);

      expect(find.text('Here is your week together'), findsOneWidget);
      expect(find.text('1 event on the calendar'), findsOneWidget);
      expect(find.text('Dinner at Marta'), findsOneWidget);
      expect(find.text('2 items ticked off'), findsOneWidget);
      expect(find.text('You: 1 · Ivan: 1'), findsOneWidget);
      expect(finished, 0);

      await next(tester);
      expect(find.text('€42,50 spent this week'), findsOneWidget);
      expect(find.text('across 1 expense'), findsOneWidget);
      expect(find.text('Biggest category: Food (€42,50)'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('checkinBudgetText'))).data,
        startsWith('€957,50 left for the rest of December, ≈ €'),
      );

      await next(tester);
      expect(find.text('How your goals are doing'), findsOneWidget);
      expect(find.text('Lisbon trip'), findsOneWidget);
      expect(find.text('+€15,00 this week'), findsOneWidget);
      expect(find.text('25% of the way there'), findsOneWidget);

      await next(tester);
      expect(find.text('A look at the week ahead'), findsOneWidget);
      expect(find.text('Cinema'), findsOneWidget);

      await next(tester);
      expect(find.text('All caught up'), findsOneWidget);
      expect(find.text('See you next Sunday.'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(finished, 1);
    });

    testWidgets('has no limit line without a monthly limit', (tester) async {
      await pumpFlow(tester, summary(limit: null));
      await next(tester);
      expect(find.byKey(const Key('checkinBudgetText')), findsNothing);
    });

    testWidgets('skips ahead to the last page', (tester) async {
      int finished = 0;
      await pumpFlow(tester, summary(), onFinished: () => finished++);
      await tester.tap(find.byKey(const Key('checkinSkip')));
      await tester.pumpAndSettle();
      expect(find.text('All caught up'), findsOneWidget);
      expect(finished, 1);
    });

    testWidgets('can be swiped between pages', (tester) async {
      await pumpFlow(tester, summary());
      await tester.fling(find.byType(PageView), const Offset(-500, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('€42,50 spent this week'), findsOneWidget);
    });

    testWidgets('solo wording drops the split and says "your week"', (
      tester,
    ) async {
      await pumpFlow(tester, summary(partner: null));
      expect(find.text('Here is your week'), findsOneWidget);
      expect(find.textContaining('You: '), findsNothing);
    });

    testWidgets('a quiet week gets one friendly line, not zeros', (
      tester,
    ) async {
      await pumpFlow(tester, summary(full: false));
      expect(find.text('A quiet week'), findsOneWidget);
      expect(find.textContaining('perfectly fine'), findsOneWidget);
      expect(find.textContaining(' 0 '), findsNothing);
      await next(tester);
      expect(find.text('All caught up'), findsOneWidget);
    });

    testWidgets('renders in the light theme too', (tester) async {
      await pumpFlow(tester, summary(), theme: AppTheme.light);
      expect(find.text('Here is your week together'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('shows over-limit and used-up budget states cleanly', (
      tester,
    ) async {
      await pumpFlow(tester, summary(limit: 4000));
      await next(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('checkinBudgetText'))).data,
        '€2,50 over your limit for December',
      );

      await tester.pumpWidget(const SizedBox());
      await pumpFlow(tester, summary(limit: 4250));
      await next(tester);
      expect(
        tester.widget<Text>(find.byKey(const Key('checkinBudgetText'))).data,
        'Your limit for December is used up',
      );
    });

    testWidgets('next week page shows payments, items due and +N more', (
      tester,
    ) async {
      final WeekSummary aheadOnly = buildWeekSummary(
        WeekInputs(
          events: [
            for (int i = 1; i <= 4; i++)
              Event(
                id: 'e$i',
                title: 'Event $i',
                startsAt: DateTime(2026, 12, 7 + i, 18),
                createdBy: 'u1',
                updatedAt: _sunday,
              ),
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
          ],
          items: [
            CheckinItem(
              text: 'Buy gift',
              createdBy: 'u1',
              createdAt: DateTime(2026, 11, 1),
              isChecked: false,
              dueDate: DateTime(2026, 12, 9),
            ),
          ],
        ),
        now: _sunday,
      );

      await pumpFlow(tester, aheadOnly);
      // Quiet week first, then Next week.
      await next(tester);
      expect(find.text('Event 1'), findsOneWidget);
      expect(find.text('Event 3'), findsOneWidget);
      expect(find.text('Event 4'), findsNothing);
      expect(find.text('+1 more'), findsOneWidget);
      expect(find.text('Netflix · €12,99'), findsOneWidget);
      expect(find.text('Buy gift'), findsOneWidget);
    });
  });

  group('WeeklyCheckinScreen', () {
    testWidgets('loads summary and records the week once finished', (
      tester,
    ) async {
      final WeeklyCheckinScheduler scheduler = schedulerAt(_sunday);
      getIt.registerFactory<CheckinCubit>(
        () => CheckinCubit(
          _CallbackSource((_) async => const WeekInputs()),
          FixedClock(_sunday),
          scheduler,
        ),
      );

      await tester.pumpWidget(_app(const WeeklyCheckinScreen()));
      await tester.pumpAndSettle();
      expect(find.text('A quiet week'), findsOneWidget);
      expect(prefs.doneWeek, isNull);

      await tester.tap(find.byKey(const Key('checkinNext')));
      await tester.pumpAndSettle();
      expect(find.text('All caught up'), findsOneWidget);
      expect(prefs.doneWeek, '2026-11-30');
    });

    testWidgets('shows a friendly error when loading fails', (tester) async {
      final WeeklyCheckinScheduler scheduler = schedulerAt(_sunday);
      getIt.registerFactory<CheckinCubit>(
        () => CheckinCubit(
          _CallbackSource((_) async => throw StateError('db error')),
          FixedClock(_sunday),
          scheduler,
        ),
      );

      await tester.pumpWidget(_app(const WeeklyCheckinScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('checkinLoadError')), findsOneWidget);
    });
  });

  group('SettingsCheckinRow', () {
    testWidgets('defaults on and toggles the reminder', (tester) async {
      final List<AnalyticsRecord> records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
      addTearDown(() => Analytics.debugRecorder = null);

      space();
      final WeeklyCheckinScheduler scheduler = schedulerAt(_wednesday);
      await tester.pumpWidget(
        _app(SettingsCheckinRow(prefs: prefs, scheduler: scheduler)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Weekly check-in on Sundays'), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tester.runAsync(() async {
        await tester.tap(find.byType(Switch));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(prefs.enabled, isFalse);
      expect(gateway.scheduled, isEmpty);

      await tester.runAsync(() async {
        await tester.tap(find.byType(Switch));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      expect(prefs.enabled, isTrue);
      expect(gateway.scheduled, hasLength(4));

      final List<AnalyticsRecord> toggles = records
          .where(
            (AnalyticsRecord r) =>
                r.type == AnalyticsEvent.checkinReminderToggled,
          )
          .toList();
      expect(toggles, hasLength(2));
      expect(toggles[0].props, <String, Object?>{'on': false});
      expect(toggles[1].props, <String, Object?>{'on': true});
    });
  });
}

class _MockStackRouter extends Mock implements StackRouter {}

class _CallbackSource implements WeekInputsSource {
  const _CallbackSource(this.handler);

  final Future<WeekInputs> Function(DateTime now) handler;

  @override
  Future<WeekInputs> load(DateTime now) => handler(now);
}
