import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/goal_celebration_gate.dart';
import 'package:oboje_app/features/finance/presentation/screens/finance_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/goal_celebration_sheet.dart';
import 'package:oboje_app/features/home/presentation/screens/home_screen.dart';

import '../../shared/widgets/theme_harness.dart';
import '../../support/haptics_recorder.dart';

void main() {
  group('GoalCelebrationGate', () {
    setUp(() async {
      await configureDependencies(env: Environment.test);
      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'u2',
        partnerId: 'u1',
        currency: 'EUR',
        user1Id: 'u1',
      );
    });

    tearDown(() => getIt.reset());

    test('returns reached uncelebrated goal and claims it once', () async {
      final GoalCelebrationGate gate = getIt<GoalCelebrationGate>();
      const List<Fund> funds = [
        Fund(id: 'f1', name: 'No target', icon: '💰', balance: 50000),
        Fund(
          id: 'f2',
          name: 'In progress',
          icon: '🚗',
          targetAmount: 100000,
          balance: 40000,
        ),
        Fund(
          id: 'f3',
          name: 'Lisbon',
          icon: '✈️',
          targetAmount: 100000,
          balance: 100000,
        ),
      ];

      await getIt<HintStore>().claim(GoalCelebrationGate.stockTakenKey);
      final Fund? next = await gate.nextPending(funds);
      expect(next?.id, 'f3');

      expect(await gate.claim('f3'), isTrue);
      expect(await gate.claim('f3'), isFalse);
      expect(await gate.isCelebrated('f3'), isTrue);
      expect(await gate.nextPending(funds), isNull);
    });

    test('goals reached before the update are not celebrated', () async {
      final GoalCelebrationGate gate = getIt<GoalCelebrationGate>();
      const Fund old = Fund(
        id: 'old',
        name: 'Sofa',
        icon: '🛋️',
        targetAmount: 100,
        balance: 100,
      );
      const Fund open = Fund(
        id: 'open',
        name: 'Lisbon',
        icon: '✈️',
        targetAmount: 100,
        balance: 40,
      );
      expect(await gate.nextPending([old, open]), isNull);
      expect(await gate.nextPending([old, open]), isNull);

      final Fund reached = open.copyWith(balance: 100);
      expect((await gate.nextPending([old, reached]))?.id, 'open');
    });
  });

  group('GoalCelebrationSheetContent', () {
    const Fund fund = Fund(
      id: 'f1',
      name: 'Lisbon',
      icon: '✈️',
      targetAmount: 100000,
      balance: 105000,
    );

    testBothThemes('renders couple copy and balance badge', (
      WidgetTester tester,
      Brightness brightness,
    ) async {
      await pumpThemed(
        tester,
        const GoalCelebrationSheetContent(
          fund: fund,
          currency: 'EUR',
          solo: false,
        ),
        brightness: brightness,
      );
      await tester.pumpAndSettle();

      expect(find.text('Goal reached!'), findsOneWidget);
      expect(find.text('You reached Lisbon together.'), findsOneWidget);
      expect(find.text('€1.050,00'), findsOneWidget);
      expect(find.text('Lovely'), findsOneWidget);
    });

    testWidgets('renders solo copy when solo', (WidgetTester tester) async {
      await pumpThemed(
        tester,
        const GoalCelebrationSheetContent(
          fund: fund,
          currency: 'EUR',
          solo: true,
        ),
        brightness: Brightness.dark,
      );
      await tester.pumpAndSettle();

      expect(find.text('You reached Lisbon.'), findsOneWidget);
    });
  });

  group('Partner synced goal celebration on Home and Money', () {
    setUp(() async {
      await configureDependencies(env: Environment.test);
      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'u2',
        partnerId: 'u1',
        currency: 'EUR',
        user1Id: 'u1',
      );
      await getIt<HintStore>().claim(GoalCelebrationGate.stockTakenKey);
    });

    tearDown(() => getIt.reset());

    Future<void> disposeTree(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    }

    Future<void> syncReachedGoal(AppDatabase db) async {
      final DateTime now = DateTime.now();
      await db.financeDao.applyRemoteFund(
        FundRow(
          id: 'f-sync',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          name: 'Lisbon',
          icon: '✈️',
          targetAmount: 100000,
        ),
      );
      await db.financeDao.applyRemoteTransaction(
        TransactionRow(
          id: 'tx-sync',
          partnershipId: 'p1',
          createdBy: 'u1',
          createdAt: now,
          updatedAt: now,
          amount: 100000,
          type: TransactionType.fundDeposit,
          fundId: 'f-sync',
          paidBy: Payer.shared,
          occurredOn: now,
          user1ShareBps: 5000,
        ),
      );
    }

    testWidgets(
      'partner opening Home celebrates synced reached goal once, not twice',
      (WidgetTester tester) async {
        final List<AnalyticsRecord> records = <AnalyticsRecord>[];
        Analytics.debugRecorder = records.add;
        addTearDown(() => Analytics.debugRecorder = null);

        final List<String> haptics = recordHaptics(tester);
        await tester.runAsync(() => syncReachedGoal(getIt<AppDatabase>()));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('goalCelebrationSheet')), findsOneWidget);
        expect(find.text('Goal reached!'), findsOneWidget);
        expect(find.text('You reached Lisbon together.'), findsOneWidget);
        expect(haptics, isNotEmpty);
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.goalCelebrated,
          ),
          hasLength(1),
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.goalCelebrated,
              )
              .props,
          isNull,
        );

        // Dismiss the sheet.
        await tester.tap(find.byKey(const Key('goalCelebrationButton')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('goalCelebrationSheet')), findsNothing);

        // Opening Money next does NOT celebrate the same goal again.
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FinanceScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('goalCelebrationSheet')), findsNothing);
        expect(
          records.where(
            (AnalyticsRecord r) => r.type == AnalyticsEvent.goalCelebrated,
          ),
          hasLength(1),
        );

        await disposeTree(tester);
      },
    );

    testWidgets(
      'partner opening Money celebrates synced reached goal when not yet celebrated',
      (WidgetTester tester) async {
        await tester.runAsync(() => syncReachedGoal(getIt<AppDatabase>()));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FinanceScreen(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('goalCelebrationSheet')), findsOneWidget);
        expect(
          await getIt<HintStore>().isClaimed(
            GoalCelebrationGate.keyFor('f-sync'),
          ),
          isTrue,
        );

        await tester.tap(find.byKey(const Key('goalCelebrationButton')));
        await tester.pumpAndSettle();

        await disposeTree(tester);
      },
    );

    testWidgets('already-celebrated goal stays quiet on Home', (
      WidgetTester tester,
    ) async {
      final List<AnalyticsRecord> records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
      addTearDown(() => Analytics.debugRecorder = null);

      await getIt<HintStore>().claim(GoalCelebrationGate.keyFor('f-sync'));
      await tester.runAsync(() => syncReachedGoal(getIt<AppDatabase>()));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('goalCelebrationSheet')), findsNothing);
      expect(
        records.where(
          (AnalyticsRecord r) => r.type == AnalyticsEvent.goalCelebrated,
        ),
        isEmpty,
      );

      await disposeTree(tester);
    });
  });
}
