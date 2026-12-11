import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/spending_overview_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/spending_category_section.dart';
import 'package:oboje_app/shared/widgets/app_empty_state.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  // See `finance_screen_test.dart` for why the tree is disposed explicitly.
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(390, 844),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const SpendingOverviewScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Seeds Groceries (two expenses, one paid by each of you) and Rent.
  Future<Category> seed(WidgetTester tester) async {
    late Category groceries;
    await tester.runAsync(() async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      await getIt<AppDatabase>().partnershipDao.upsertProfile(
        ProfilesCompanion(
          userId: const Value<String>('u2'),
          displayName: const Value<String>('Ana Horvat'),
          updatedAt: Value<DateTime>(DateTime.now()),
        ),
      );
      groceries = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      final Category rent = await repository.addCategory(
        name: 'Rent',
        icon: '🏠',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await repository.addTransaction(
        amount: 4000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
        note: 'Weekly shop',
      );
      await repository.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user2,
        occurredOn: DateTime.now(),
        note: 'Bakery',
      );
      await repository.addTransaction(
        amount: 14000,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });
    return groceries;
  }

  testWidgets('empty month shows a calm empty state with Add expense', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(
      find.descendant(
        of: find.byType(AppEmptyState),
        matching: find.textContaining('No spending in'),
      ),
      findsOneWidget,
    );
    expect(find.text('Add expense'), findsOneWidget);
    expect(find.text('BY CATEGORY'), findsNothing);
    expect(find.byKey(const Key('spendingTrendsSection')), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('shows the total, categories ranked and a first-month chip', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(tester);

    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€200,00',
      ),
      findsOneWidget,
    );
    expect(find.text('First month'), findsOneWidget);
    expect(find.text('BY CATEGORY'), findsOneWidget);
    // Rent (140) outranks Groceries (60): 70% and 30%.
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);
    final Finder inCategories = find.byType(SpendingCategorySection);
    final double rentY = tester
        .getTopLeft(
          find.descendant(of: inCategories, matching: find.text('Rent')),
        )
        .dy;
    final double groceriesY = tester
        .getTopLeft(
          find.descendant(of: inCategories, matching: find.text('Groceries')),
        )
        .dy;
    expect(rentY, lessThan(groceriesY));

    await disposeTree(tester);
  });

  testWidgets('tapping a category lists its expenses, tapping again hides', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(tester);

    expect(find.text('Weekly shop'), findsNothing);

    final Finder groceriesRow = find.descendant(
      of: find.byType(SpendingCategorySection),
      matching: find.text('Groceries'),
    );
    await tester.tap(groceriesRow);
    await tester.pumpAndSettle();
    expect(find.text('Weekly shop'), findsOneWidget);
    expect(find.text('Bakery'), findsOneWidget);

    await tester.tap(groceriesRow);
    await tester.pumpAndSettle();
    expect(find.text('Weekly shop'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('who-paid shows both first names with their amounts', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(tester);
    await tester.scrollUntilVisible(
      find.text('You paid €180,00'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('You paid €180,00'), findsOneWidget);
    expect(find.text('Ana paid €20,00'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the who-paid bar and the category share bars have a height', (
    tester,
  ) async {
    await seed(tester);
    await pumpScreen(tester);

    final Finder shareBars = find.descendant(
      of: find.byType(SpendingCategorySection),
      matching: find.byType(FractionallySizedBox),
    );
    expect(shareBars, findsWidgets);
    for (final Element e in shareBars.evaluate()) {
      final Size size = tester.getSize(find.byWidget(e.widget));
      expect(size.height, 4);
      expect(size.width, greaterThan(0));
    }

    await tester.scrollUntilVisible(
      find.byKey(const Key('spendingWhoPaidBar')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final Finder segments = find.descendant(
      of: find.byKey(const Key('spendingWhoPaidBar')),
      matching: find.byType(ColoredBox),
    );
    expect(segments, findsWidgets);
    for (final Element e in segments.evaluate()) {
      final Size size = tester.getSize(find.byWidget(e.widget));
      expect(size.height, 10);
      expect(size.width, greaterThan(0));
    }

    await disposeTree(tester);
  });

  testWidgets('does not overflow at text scale 2.0 on 360x640', (tester) async {
    await seed(tester);
    await pumpScreen(tester, textScale: 2, size: const Size(360, 640));
    expect(tester.takeException(), isNull);

    final Finder groceriesRow = find.descendant(
      of: find.byType(SpendingCategorySection),
      matching: find.text('Groceries'),
    );
    await tester.ensureVisible(groceriesRow);
    await tester.pumpAndSettle();
    await tester.tap(groceriesRow);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await disposeTree(tester);
  });
}
