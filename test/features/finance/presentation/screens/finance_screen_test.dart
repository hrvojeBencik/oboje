import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:oboje_app/features/finance/presentation/widgets/transaction_row.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/attachments/data/attachment_files.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/presentation/screens/finance_screen.dart';
import 'package:oboje_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';

import '../../../../support/plus_test_support.dart';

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

  Future<void> pumpFinance(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const FinanceScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('free: the overview entry carries a Plus badge and opens the '
      'paywall', (tester) async {
    usePlus(plus: false);
    await pumpFinance(tester);
    expect(
      find.descendant(
        of: find.ancestor(
          of: find.byIcon(Icons.donut_large_outlined),
          matching: find.byType(Stack),
        ),
        matching: find.byKey(const Key('plusBadge')),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byIcon(Icons.donut_large_outlined));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
    final double first = tester
        .getTopLeft(find.byKey(const Key('plusBenefit_overview')))
        .dy;
    expect(
      first,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('plusBenefit_photos'))).dy,
      ),
    );
    await tester.tap(find.byKey(const Key('plusCloseButton')));
    await tester.pumpAndSettle();
    await disposeTree(tester);
  });

  testWidgets('empty state offers Add expense', (tester) async {
    await pumpFinance(tester);

    expect(find.text('No expenses this month'), findsOneWidget);
    expect(find.text('Add expense'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    'shows the month total and a seeded expense grouped under today',
    (tester) async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      await tester.runAsync(() async {
        final Category category = await repository.addCategory(
          name: 'Groceries',
          icon: '🛒',
          color: '#FF8A65',
          kind: CategoryKind.expense,
        );
        await repository.addTransaction(
          amount: 6430,
          type: TransactionType.expense,
          categoryId: category.id,
          paidBy: Payer.user1,
          occurredOn: DateTime.now(),
        );
      });

      await pumpFinance(tester);

      // The header total (a rolling AppAmountText) and the row
      // (TransactionRow: expenses carry no sign).
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is AppAmountText && w.text == '€64,30',
        ),
        findsOneWidget,
      );
      expect(find.text('€64,30'), findsOneWidget);
      expect(find.textContaining('−€64,30'), findsNothing);
      expect(find.textContaining('TODAY'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets('shows the month spend with no balance or Settle up, even '
      'when one partner paid more', (tester) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category category = await repository.addCategory(
        name: 'Rent',
        icon: '🏠',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
      // u1 pays everything: 1.0 showed "Ana owes you €50,00" here.
      await repository.addTransaction(
        amount: 10000,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpFinance(tester);

    expect(find.textContaining('owe'), findsNothing);
    expect(find.text('Settle up'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€100,00',
      ),
      findsWidgets,
    );

    await disposeTree(tester);
  });

  testWidgets('segment switch shows the Funds empty state', (tester) async {
    await pumpFinance(tester);

    await tester.tap(find.text('Funds'));
    await tester.pumpAndSettle();

    expect(find.text('No funds yet'), findsOneWidget);
    expect(find.text('New fund'), findsWidgets);

    await disposeTree(tester);
  });

  testWidgets('swipe-delete a transaction shows undo, and Undo restores it', (
    tester,
  ) async {
    final FinanceRepository repository = getIt<FinanceRepository>();
    await tester.runAsync(() async {
      final Category category = await repository.addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      await repository.addTransaction(
        amount: 6430,
        type: TransactionType.expense,
        categoryId: category.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpFinance(tester);
    expect(
      find.descendant(
        of: find.byType(TransactionRow),
        matching: find.text('€64,30'),
      ),
      findsOneWidget,
    );

    // Not `find.text('Groceries')`: that label also appears on the
    // filter chip above the list, so it matches two widgets — the
    // `Dismissible` wrapping the transaction row is unambiguous.
    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Transaction deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.descendant(
        of: find.byType(TransactionRow),
        matching: find.text('€64,30'),
      ),
      findsOneWidget,
    );
    expect(find.text('Transaction deleted'), findsNothing);

    await disposeTree(tester);
  });

  group('scan receipt from Money tab', () {
    testWidgets('free: scan receipt button opens paywall on scan benefit', (
      tester,
    ) async {
      usePlus(plus: false);
      await pumpFinance(tester);

      await tester.tap(find.byKey(const Key('financeScanReceiptButton')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      final double scan = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_scan')))
          .dy;
      final double photos = tester
          .getTopLeft(find.byKey(const Key('plusBenefit_photos')))
          .dy;
      expect(scan, lessThan(photos));

      await tester.tap(find.byKey(const Key('plusCloseButton')));
      await tester.pumpAndSettle();
      await disposeTree(tester);
    });

    testWidgets(
      'plus: scan receipt button opens AddTransactionSheet and fills amount and photo',
      (tester) async {
        usePlus(plus: true);
        tester.view.physicalSize = const Size(393, 852) * 3;
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.runAsync(() async {
          final Directory tempDir = await Directory.systemTemp.createTemp(
            'finance_screen_scan_',
          );
          getIt.unregister<AttachmentFiles>();
          getIt.registerLazySingleton<AttachmentFiles>(
            () => AttachmentFiles(dirProvider: () async => tempDir),
          );
          await getIt<FinanceRepository>().addCategory(
            name: 'Groceries',
            icon: '🛒',
            color: '#FF8A65',
            kind: CategoryKind.expense,
          );
        });
        (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [
          RecognizedLine('ZA PLATITI 19,95 EUR'),
        ];

        await pumpFinance(tester);
        await tester.tap(find.byKey(const Key('financeScanReceiptButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Take photo'));
        await tester.pump();
        for (
          int i = 0;
          i < 200 &&
              find.byKey(const Key('receiptScanBanner')).evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(find.byType(AddTransactionSheet), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is AppAmountText && w.text == '€19,95',
          ),
          findsOneWidget,
        );
        expect(find.byType(Image), findsOneWidget);

        await disposeTree(tester);
      },
    );

    testWidgets('hidden on Funds segment', (tester) async {
      await pumpFinance(tester);
      expect(find.byKey(const Key('financeScanReceiptButton')), findsOneWidget);

      await tester.tap(find.text('Funds'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('financeScanReceiptButton')), findsNothing);

      await disposeTree(tester);
    });
  });
}
