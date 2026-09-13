import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart' show CategoryKind;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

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

  // See `quick_add_item_sheet_test.dart` for why the tree is disposed
  // explicitly (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // The sheet (type segment, amount, chips, payer, date/receipt/note
  // chips and the full numpad) is taller than flutter_test's default
  // 800x600 surface, which leaves the numpad's bottom rows and the Save
  // button off-screen — `tester.tap` on an off-screen widget silently
  // misses. See `email_auth_form_test.dart` for the same pattern.
  void useTallSurface(WidgetTester tester) {
    final Size originalSize = tester.view.physicalSize;
    final double originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(393 * 3, 1400 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalRatio;
      tester.view.reset();
    });
  }

  Future<void> pumpSheetOpener(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAddTransactionSheet(context),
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

  testWidgets(
    'typing 64,30, picking Groceries and saving creates the transaction',
    (tester) async {
      // Real Drift/sqlite3 FFI round trip, same as `quick_add_item_sheet_test`.
      await tester.runAsync(() async {
        await getIt<FinanceRepository>().addCategory(
          name: 'Groceries',
          icon: '🛒',
          color: '#FF8A65',
          kind: CategoryKind.expense,
        );
      });

      await pumpSheetOpener(tester);

      for (final String key in ['6', '4', ',', '3', '0']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }

      expect(find.text('€ 64,30'), findsOneWidget);

      await tester.tap(find.text('Groceries'));
      await tester.pump();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // The sheet pops itself once `AddTransactionCubit` emits `saved`.
      expect(find.text('open'), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);

      List<Transaction> transactions = const <Transaction>[];
      await tester.runAsync(() async {
        transactions = await getIt<FinanceRepository>()
            .watchTransactions()
            .first;
      });

      expect(transactions, hasLength(1));
      expect(transactions.single.amount, 6430);
      expect(transactions.single.categoryId, isNotNull);

      await disposeTree(tester);
    },
  );

  testWidgets('Save stays disabled until an amount and a category are set', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
    });

    await pumpSheetOpener(tester);

    AppButton saveButton() =>
        tester.widget<AppButton>(find.widgetWithText(AppButton, 'Save'));

    expect(saveButton().onPressed, isNull);

    await tester.tap(find.text('6'));
    await tester.pump();
    expect(
      saveButton().onPressed,
      isNull,
      reason: 'an amount alone is not enough without a category',
    );

    await tester.tap(find.text('Groceries'));
    await tester.pump();
    expect(saveButton().onPressed, isNotNull);

    await disposeTree(tester);
  });

  testWidgets('switching to Fund hides the payer segment and shows funds', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().createFund(name: 'Holiday', icon: '✈️');
    });

    await pumpSheetOpener(tester);

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.text('open')),
    );
    expect(find.text(l10n.payerMe), findsOneWidget);

    await tester.tap(find.text(l10n.typeFund));
    await tester.pump();

    expect(find.text(l10n.payerMe), findsNothing);
    expect(find.text('Holiday'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the Save button stays reachable once the keyboard opens for the '
      'note field', (tester) async {
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
    });

    // A realistic phone-sized surface (393x600 logical px, matching
    // the simulator device used for manual verification) — unlike
    // `useTallSurface`, deliberately NOT tall enough to fit the whole
    // sheet without scrolling once the keyboard also claims space.
    tester.view.physicalSize = const Size(393 * 3, 600 * 3);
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
                onPressed: () => showAddTransactionSheet(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Reveal the note field (it's `autofocus`, so this also focuses
    // it), then simulate the keyboard opening (300 logical px = 900
    // physical px at devicePixelRatio 3) the way the real on-screen
    // keyboard would once the field is focused.
    await tester.tap(find.text('Note'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 900);
    await tester.pumpAndSettle();

    expect(
      tester.takeException(),
      isNull,
      reason: 'the sheet must not overflow once the keyboard opens',
    );

    final Finder scrollView = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(SingleChildScrollView),
    );
    expect(scrollView, findsOneWidget);
    expect(
      tester.widget<SingleChildScrollView>(scrollView).keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );

    expect(
      find.text('Save'),
      findsOneWidget,
      reason: 'Save must still be reachable, not scrolled/clipped away',
    );
    expect(
      tester.getRect(find.text('Save')).bottom,
      lessThanOrEqualTo(600),
      reason:
          'Save must be within the (keyboard-shrunk) viewport, not '
          'pushed below it',
    );

    await disposeTree(tester);
  });
}
