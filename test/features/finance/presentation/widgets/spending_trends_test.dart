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

  testWidgets('tapping a trends bar moves the overview to that month, '
      'range toggle and category filter update chart and track events', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final DateTime now = DateTime.now();
    final DateTime prevMonth = DateTime(now.year, now.month - 1, 10);
    final String prevKey =
        'trendsBar_${prevMonth.year}-${prevMonth.month.toString().padLeft(2, '0')}';

    late Category groceries;
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      groceries = await repo.addCategory(
        name: 'Groceries',
        icon: 'cart',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repo.addTransaction(
        amount: 9000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: prevMonth,
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SpendingOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Current month is empty, yet Trends section is still visible!
    expect(find.byKey(const Key('spendingTrendsSection')), findsOneWidget);

    // Toggle 12 months.
    await tester.ensureVisible(find.text('12 months'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12 months'));
    await tester.pumpAndSettle();

    // Filter to Groceries chip.
    await tester.ensureVisible(find.byKey(Key('trendsChip_${groceries.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key('trendsChip_${groceries.id}')));
    await tester.pumpAndSettle();

    // Tap the previous month's bar -> overview switches to previous month (€90,00).
    await tester.ensureVisible(find.byKey(Key(prevKey)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(prevKey)));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€90,00',
      ),
      findsOneWidget,
    );

    expect(events.any((e) => e.type == AnalyticsEvent.trendsViewed), isTrue);
    expect(
      events.any(
        (e) =>
            e.type == AnalyticsEvent.trendsRangeChanged &&
            e.props?['range'] == 12,
      ),
      isTrue,
    );
    expect(
      events.any(
        (e) =>
            e.type == AnalyticsEvent.trendsFiltered &&
            e.props?['scope'] == 'category',
      ),
      isTrue,
    );
    expect(
      events.any((e) => e.type == AnalyticsEvent.trendsMonthTapped),
      isTrue,
    );

    await disposeTree(tester);
  });
}
