import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/spending_overview_screen.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:oboje_app/shared/widgets/app_empty_state.dart';

void main() {
  late List<({String type, Map<String, Object?>? props, num? value})> events;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  /// The 10th of the month [back] months before this one.
  DateTime monthsAgo(int back) {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month - back, 10);
  }

  String barKey(int back) {
    final DateTime m = monthsAgo(back);
    return 'trendsBar_${m.year}-${m.month.toString().padLeft(2, '0')}';
  }

  late Category groceries;
  late Category dining;

  Future<void> seed(
    WidgetTester tester,
    Map<int, int> groceriesByMonthsAgo, [
    Map<int, int> diningByMonthsAgo = const <int, int>{},
  ]) async {
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      groceries = await repo.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      dining = await repo.addCategory(
        name: 'Dining',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      for (final MapEntry<int, int> e in groceriesByMonthsAgo.entries) {
        await repo.addTransaction(
          amount: e.value,
          type: TransactionType.expense,
          categoryId: groceries.id,
          paidBy: Payer.user1,
          occurredOn: monthsAgo(e.key),
        );
      }
      for (final MapEntry<int, int> e in diningByMonthsAgo.entries) {
        await repo.addTransaction(
          amount: e.value,
          type: TransactionType.expense,
          categoryId: dining.id,
          paidBy: Payer.user1,
          occurredOn: monthsAgo(e.key),
        );
      }
    });
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(393, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SpendingOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  String caption(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('trendsCaption'))).data!;

  Future<void> tapBar(WidgetTester tester, int back) async {
    await tester.ensureVisible(find.byKey(Key(barKey(back))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(barKey(back))));
    await tester.pumpAndSettle();
  }

  bool overviewShows(String amount) => find
      .byWidgetPredicate((Widget w) => w is AppAmountText && w.text == amount)
      .evaluate()
      .isNotEmpty;

  testWidgets('caption and average label compare the month to the average, '
      'and follow the bar you tap', (tester) async {
    // Four months from the first one with spending (3 months ago), sum
    // 12000 -> average 3000. Two months ago is a gap that counts as zero.
    await seed(tester, <int, int>{0: 6000, 1: 3000, 3: 3000});
    await pumpScreen(tester);

    expect(caption(tester), '€30,00 more than your 4-month average');
    expect(find.text('Avg €30,00'), findsOneWidget);

    // Equal to the average.
    await tapBar(tester, 1);
    expect(caption(tester), 'Right on your 4-month average');
    expect(overviewShows('€30,00'), isTrue);

    // A month before the first spending is below the average by the whole
    // average.
    await tapBar(tester, 4);
    expect(caption(tester), '€30,00 less than your 4-month average');

    // The gap month counts as zero.
    await tapBar(tester, 2);
    expect(caption(tester), '€30,00 less than your 4-month average');

    // Back to a month above the average.
    await tapBar(tester, 0);
    expect(caption(tester), '€30,00 more than your 4-month average');
    expect(overviewShows('€60,00'), isTrue);

    expect(
      events.where((e) => e.type == AnalyticsEvent.trendsMonthTapped),
      hasLength(4),
    );
    await disposeTree(tester);
  });

  testWidgets('12 months changes the window, the caption and tracks it', (
    tester,
  ) async {
    // 11 months ago is only in the 12-month window.
    await seed(tester, <int, int>{0: 1200, 11: 2400});
    await pumpScreen(tester);

    expect(find.byKey(Key(barKey(11))), findsNothing);
    // Only this month has spending in the 6-month window: too new to compare.
    expect(caption(tester), 'Your trend fills in as the months go by');
    expect(find.byKey(const Key('trendsAverageLabel')), findsNothing);

    await tester.ensureVisible(find.text('12 months'));
    await tester.tap(find.text('12 months'));
    await tester.pumpAndSettle();

    expect(find.byKey(Key(barKey(11))), findsOneWidget);
    // Sum 3600 / 12 = 300 average; this month is 1200 -> 900 more.
    expect(caption(tester), '€9,00 more than your 12-month average');
    expect(find.text('Avg €3,00'), findsOneWidget);

    await tester.tap(find.text('6 months'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key(barKey(11))), findsNothing);

    expect(
      events
          .where((e) => e.type == AnalyticsEvent.trendsRangeChanged)
          .map((e) => e.props?['range']),
      <Object?>[12, 6],
    );
    expect(
      events.where((e) => e.type == AnalyticsEvent.trendsViewed),
      hasLength(1),
    );
    await disposeTree(tester);
  });

  testWidgets('category chips list All plus the top categories and filter '
      'the caption', (tester) async {
    await seed(tester, <int, int>{0: 6000}, <int, int>{2: 6000});
    await pumpScreen(tester);

    expect(find.byKey(const Key('trendsChip_all')), findsOneWidget);
    expect(find.byKey(Key('trendsChip_${groceries.id}')), findsOneWidget);
    expect(find.byKey(Key('trendsChip_${dining.id}')), findsOneWidget);

    // Dining only: average 6000 / 3 months = 2000, this month 0.
    await tester.ensureVisible(find.byKey(Key('trendsChip_${dining.id}')));
    await tester.tap(find.byKey(Key('trendsChip_${dining.id}')));
    await tester.pumpAndSettle();
    expect(caption(tester), '€20,00 less than your 3-month average');

    // All: 12000 / 3 months = 4000, this month 6000.
    await tester.tap(find.byKey(const Key('trendsChip_all')));
    await tester.pumpAndSettle();
    expect(caption(tester), '€20,00 more than your 3-month average');

    expect(
      events
          .where((e) => e.type == AnalyticsEvent.trendsFiltered)
          .map((e) => e.props?['scope']),
      <Object?>['category', 'all'],
    );
    await disposeTree(tester);
  });

  testWidgets('trends stay visible when the selected month has no spending, '
      'next to the empty state', (tester) async {
    await seed(tester, <int, int>{2: 6000});
    await pumpScreen(tester);

    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.byKey(const Key('spendingTrendsSection')), findsOneWidget);
    expect(caption(tester), '€20,00 less than your 3-month average');

    // Tapping the month with spending replaces the empty state.
    await tapBar(tester, 2);
    expect(find.byType(AppEmptyState), findsNothing);
    expect(find.byKey(const Key('spendingTrendsSection')), findsOneWidget);
    expect(overviewShows('€60,00'), isTrue);
    await disposeTree(tester);
  });

  testWidgets('with no spending anywhere the caption says so and there is no '
      'average label', (tester) async {
    await seed(tester, const <int, int>{});
    await pumpScreen(tester);

    expect(find.byKey(const Key('spendingTrendsSection')), findsOneWidget);
    expect(caption(tester), 'No spending in the last 6 months');
    expect(find.byKey(const Key('trendsAverageLabel')), findsNothing);
    expect(find.byKey(const Key('trendsChip_all')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('trends.viewed fires once per visit and again on the next '
      'visit', (tester) async {
    await seed(tester, <int, int>{0: 1000, 1: 500});
    await pumpScreen(tester);
    await tapBar(tester, 1);
    await tapBar(tester, 0);
    expect(
      events.where((e) => e.type == AnalyticsEvent.trendsViewed),
      hasLength(1),
    );

    await disposeTree(tester);
    await pumpScreen(tester);
    expect(
      events.where((e) => e.type == AnalyticsEvent.trendsViewed),
      hasLength(2),
    );
    await disposeTree(tester);
  });
}
