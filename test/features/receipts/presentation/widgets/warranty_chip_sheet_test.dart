import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:oboje_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:oboje_app/features/receipts/domain/warranty_presets.dart';
import 'package:oboje_app/features/receipts/presentation/widgets/overview_receipts_action.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  late List<AnalyticsRecord> events;
  final DateTime now = DateTime(2026, 12, 11, 10);

  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt.unregister<Clock>();
    getIt.registerSingleton<Clock>(FixedClock(now));
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
    events = <AnalyticsRecord>[];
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

  Future<void> seedExpenseCategory(WidgetTester tester) async {
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Electronics',
        icon: 'devices',
        color: '#4463FF',
        kind: CategoryKind.expense,
      );
    });
  }

  Future<void> openSheet(
    WidgetTester tester, {
    AddTransactionPrefill? prefill,
  }) async {
    tester.view.physicalSize = const Size(393, 852) * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    showAddTransactionSheet(context, prefill: prefill),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> scrollChipRowToWarranty(WidgetTester tester) async {
    final Finder chip = find.byKey(const Key('warrantyChip'));
    await tester.scrollUntilVisible(
      chip,
      150,
      scrollable: find.byType(Scrollable).at(1),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Plus off: tapping warranty chip opens the Plus paywall', (
    WidgetTester tester,
  ) async {
    usePlus(plus: false);
    await seedExpenseCategory(tester);
    await openSheet(tester);

    await scrollChipRowToWarranty(tester);
    await tester.tap(find.byKey(const Key('warrantyChip')));
    await tester.pumpAndSettle();

    expect(
      events.singleWhere((e) => e.type == AnalyticsEvent.paywallViewed).props,
      {'feature': 'receipts'},
    );

    await disposeTree(tester);
  });

  testWidgets(
    'warranty chip is shown only for expenses, hidden for income/fund',
    (WidgetTester tester) async {
      usePlus(plus: true);
      await seedExpenseCategory(tester);
      await openSheet(tester);

      expect(find.byKey(const Key('warrantyChip')), findsOneWidget);

      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('warrantyChip')), findsNothing);

      await tester.tap(find.text('Fund'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('warrantyChip')), findsNothing);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'Plus on: setting a 2y warranty updates chip label, saves to DB, and tracks warranty.set',
    (WidgetTester tester) async {
      usePlus(plus: true);
      await seedExpenseCategory(tester);
      await openSheet(tester);

      // Type 50 on numpad
      await tester.tap(find.text('5'));
      await tester.tap(find.text('0'));
      await tester.pumpAndSettle();

      await scrollChipRowToWarranty(tester);
      await tester.tap(find.byKey(const Key('warrantyChip')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('warrantyPreset_1y')), findsOneWidget);
      expect(find.byKey(const Key('warrantyPreset_2y')), findsOneWidget);
      expect(find.byKey(const Key('warrantyPreset_3y')), findsOneWidget);
      expect(find.byKey(const Key('warrantyPickDateRow')), findsOneWidget);
      expect(find.byKey(const Key('warrantyRemoveRow')), findsNothing);

      await tester.tap(find.byKey(const Key('warrantyPreset_2y')));
      await tester.pumpAndSettle();

      expect(find.text('Warranty until 11 Dec 2028'), findsOneWidget);

      await tester.tap(find.text('Add expense'));
      await tester.pumpAndSettle();

      final List<TransactionRow> rows = await tester.runAsync(
        () => getIt<AppDatabase>()
            .select(getIt<AppDatabase>().transactions)
            .get(),
      ) as List<TransactionRow>;
      expect(rows.single.warrantyUntil, DateTime(2028, 12, 11));
      expect(
        events.singleWhere((e) => e.type == AnalyticsEvent.warrantySet).props,
        {'preset': '2y'},
      );

      await disposeTree(tester);
    },
  );

  testWidgets(
    'editing an expense with warranty lets user remove it and tracks warranty.cleared',
    (WidgetTester tester) async {
      usePlus(plus: true);
      await seedExpenseCategory(tester);
      final Transaction existing = await tester.runAsync(() async {
        final cat =
            (await getIt<FinanceRepository>().watchCategories().first).single;
        return getIt<FinanceRepository>().addTransaction(
          amount: 8000,
          type: TransactionType.expense,
          categoryId: cat.id,
          paidBy: Payer.user1,
          occurredOn: DateTime(2026, 12, 11),
          note: 'Headphones',
          warrantyUntil: DateTime(2027, 12, 11),
        );
      }) as Transaction;

      await openSheet(
        tester,
        prefill: AddTransactionPrefill.existing(existing),
      );

      await scrollChipRowToWarranty(tester);
      expect(find.text('Warranty until 11 Dec 2027'), findsOneWidget);

      await tester.tap(find.byKey(const Key('warrantyChip')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('warrantyRemoveRow')));
      await tester.pumpAndSettle();

      expect(find.text('Warranty'), findsOneWidget);

      await tester.tap(find.text('Save changes'));
      await tester.pumpAndSettle();

      final TransactionRow? updated = await tester.runAsync<TransactionRow?>(
        () => getIt<AppDatabase>().financeDao.getTransaction(existing.id),
      );
      expect(updated?.warrantyUntil, isNull);
      expect(
        events.where((e) => e.type == AnalyticsEvent.warrantyCleared),
        hasLength(1),
      );

      await disposeTree(tester);
    },
  );

  testWidgets('OverviewReceiptsAction gates behind PlusFeature.receipts', (
    WidgetTester tester,
  ) async {
    usePlus(plus: false);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: OverviewReceiptsAction())),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('overviewReceiptsButton')));
    await tester.pumpAndSettle();

    expect(
      events.singleWhere((e) => e.type == AnalyticsEvent.paywallViewed).props,
      {'feature': 'receipts'},
    );

    await disposeTree(tester);
  });

  test(
    'AddTransactionCubit tracks warranty.set for 1y, 3y, and custom presets',
    () async {
      usePlus(plus: true);
      final cat = await getIt<FinanceRepository>().addCategory(
        name: 'Tech',
        icon: 'devices',
        color: '#4463FF',
        kind: CategoryKind.expense,
      );

      Future<void> saveWith(DateTime date, WarrantyPreset preset) async {
        final AddTransactionCubit cubit = getIt<AddTransactionCubit>();
        cubit.start();
        await pumpEventQueue();
        cubit.selectCategory(cat.id);
        cubit.keyPressed('9');
        cubit.keyPressed('9');
        cubit.selectWarranty(date, preset: preset);
        await cubit.submit();
        await cubit.close();
      }

      await saveWith(DateTime(2027, 12, 11), WarrantyPreset.oneYear);
      await saveWith(DateTime(2029, 12, 11), WarrantyPreset.threeYears);
      await saveWith(DateTime(2028, 4, 15), WarrantyPreset.custom);

      expect(
        events
            .where((e) => e.type == AnalyticsEvent.warrantySet)
            .map((e) => e.props?['preset'])
            .toList(),
        ['1y', '3y', 'custom'],
      );
    },
  );
}
