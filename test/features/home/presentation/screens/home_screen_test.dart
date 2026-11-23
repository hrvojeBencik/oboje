import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/calendar/domain/repositories/events_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/home/presentation/screens/home_screen.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';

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

  // See `lists_screen_test.dart` for why the tree is disposed explicitly
  // (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state when there is nothing at all', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text("You're all set"), findsOneWidget);
    expect(find.text('Active lists'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('a month with only income keeps the hero, not the empty state', (
    tester,
  ) async {
    final FinanceRepository finance = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category salary = await finance.addCategory(
        name: 'Salary',
        icon: '💼',
        color: '#4A6B5D',
        kind: CategoryKind.income,
      );
      await finance.addTransaction(
        amount: 250000,
        type: TransactionType.income,
        categoryId: salary.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpHome(tester);

    expect(find.text("You're all set"), findsNothing);
    expect(find.byType(AppAmountText), findsWidgets);

    await disposeTree(tester);
  });

  testWidgets('renders every section once lists, spend and events exist', (
    tester,
  ) async {
    final ListsRepository lists = getIt<ListsRepository>();
    final FinanceRepository finance = getIt<FinanceRepository>();
    final EventsRepository events = getIt<EventsRepository>();

    await tester.runAsync(() async {
      await lists.createList(name: 'Groceries', type: ListType.simple);

      final Category category = await finance.addCategory(
        name: 'Rent',
        icon: '🏠',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      await finance.addTransaction(
        amount: 6430,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );

      await events.addEvent(
        title: 'Anniversary dinner',
        startsAt: DateTime.now().add(const Duration(days: 12)),
        isPinned: true,
      );
      await events.addEvent(
        title: "Dinner at Ana's",
        startsAt: DateTime.now().add(const Duration(days: 1)),
      );
    });

    await pumpHome(tester);

    expect(find.text('Active lists'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    // The spend hero: this month's one expense of 64,30, nothing owed.
    expect(find.byKey(const Key('homeSpendHero')), findsOneWidget);
    expect(find.text('Settle up'), findsNothing);
    expect(find.text('1 expense'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€64,30',
      ),
      findsOneWidget,
    );
    expect(find.text('Anniversary dinner'), findsOneWidget);

    // "Upcoming" sits below the fold: scroll the body's `ListView` to
    // bring it (and the second event) into the built tree before
    // looking for them.
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Anniversary dinner'), findsWidgets);
    expect(find.text("Dinner at Ana's"), findsOneWidget);

    await disposeTree(tester);
  });

  Future<void> addItems(AppDatabase db, {required String by}) async {
    final DateTime at = DateTime.now().subtract(const Duration(minutes: 150));
    await db.listsDao.upsertList(
      ListsCompanion.insert(
        id: 'l1',
        partnershipId: 'p1',
        createdBy: 'u1',
        createdAt: at,
        updatedAt: at,
        name: 'Groceries',
        type: ListType.simple,
        position: 0,
      ),
    );
    for (var n = 0; n < 3; n++) {
      await db.listsDao.upsertItem(
        ListItemsCompanion.insert(
          id: 'i$n',
          partnershipId: 'p1',
          createdBy: by,
          createdAt: at.add(Duration(seconds: n)),
          updatedAt: at,
          listId: 'l1',
          itemText: 'Milk $n',
          position: n,
        ),
      );
    }
  }

  testWidgets("shows the partner's recent activity, bursts grouped", (
    tester,
  ) async {
    await tester.runAsync(() => addItems(getIt<AppDatabase>(), by: 'u2'));

    await pumpHome(tester);

    expect(find.byKey(const Key('homeActivitySection')), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);
    // The partner has no profile row in this test, hence the fallback name.
    expect(
      find.text('Former partner added 3 items to Groceries'),
      findsOneWidget,
    );
    expect(find.text('2 h ago'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('hides the activity section when only I have been active', (
    tester,
  ) async {
    await tester.runAsync(() => addItems(getIt<AppDatabase>(), by: 'u1'));

    await pumpHome(tester);

    expect(find.text('Groceries'), findsWidgets);
    expect(find.byKey(const Key('homeActivitySection')), findsNothing);
    expect(find.text('Recent activity'), findsNothing);

    await disposeTree(tester);
  });
}
