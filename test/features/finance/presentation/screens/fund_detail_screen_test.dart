import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/screens/fund_detail_screen.dart';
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

  // See `add_transaction_sheet_test.dart` for why a taller surface is
  // needed: Deposit/Withdraw open that sheet, whose numpad + Save button
  // overflow the default 800x600 test surface.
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

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // [seedDeposit] is written inside the *same* `runAsync` call that
  // creates the fund, before the widget (and its live `watchFund`/
  // `watchTransactions` subscriptions) exists at all — a second
  // `runAsync` real-DB write issued *after* the tree is already pumped
  // and subscribed never resolves (its Future simply never completes),
  // unlike a plain `Future.delayed` (see `item_detail_sheet_test.dart`'s
  // "choosing "Choose from library"..." test for the one case in this
  // codebase where interleaving is unavoidable, and the
  // alternate-real-wait-with-pump loop that works around it there).
  Future<Fund> pumpDetail(
    WidgetTester tester, {
    int? targetAmount,
    int? seedDeposit,
  }) async {
    useTallSurface(tester);
    late Fund fund;
    await tester.runAsync(() async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      fund = await repository.createFund(
        name: 'Italy trip',
        icon: 'plane',
        targetAmount: targetAmount,
      );
      if (seedDeposit != null) {
        await repository.addTransaction(
          amount: seedDeposit,
          type: TransactionType.fundDeposit,
          fundId: fund.id,
          paidBy: Payer.shared,
          occurredOn: DateTime.now(),
        );
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FundDetailScreen(fundId: fund.id),
      ),
    );
    await tester.pumpAndSettle();
    return fund;
  }

  Future<void> typeAmount(WidgetTester tester, List<String> keys) async {
    for (final String key in keys) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
  }

  testWidgets('shows a zero balance and no history for a fresh fund', (
    tester,
  ) async {
    await pumpDetail(tester, targetAmount: 200000);

    expect(find.text('Italy trip'), findsOneWidget);
    expect(find.text('€0,00 of €2.000,00'), findsOneWidget);
    expect(find.text('History'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('Deposit adds to the balance and appears in History', (
    tester,
  ) async {
    await pumpDetail(tester);

    await tester.tap(find.text('Deposit'));
    await tester.pumpAndSettle();
    await typeAmount(tester, ['3', ',', '0', '0']);
    await tester.tap(find.text('Add to fund'));
    await tester.pumpAndSettle();

    expect(find.text('€3,00'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Deposit'), findsWidgets);

    await disposeTree(tester);
  });

  testWidgets('Withdraw for more than the balance disables Save and shows the '
      'available balance, instead of letting the user hit an unrecoverable '
      'spinner', (tester) async {
    await pumpDetail(tester, seedDeposit: 10000);
    expect(find.text('€100,00'), findsOneWidget);

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.text('Italy trip')),
    );

    await tester.tap(find.text('Withdraw'));
    await tester.pumpAndSettle();

    // The sheet's one-shot fund-balance load has landed.
    expect(find.text(l10n.availableBalance('€100,00')), findsOneWidget);

    await typeAmount(tester, ['1', '5', '0', ',', '0', '0']);

    // The guard (add_transaction_sheet.dart's `_exceedsFundBalance`)
    // disables Save client-side before the amount ever reaches the
    // repository, so there's nothing here for `submit` to fail on —
    // unlike before this fix, when the same over-balance amount hit
    // `FinanceFailure('insufficient_funds')` and left the sheet stuck
    // on a spinner (see `add_transaction_cubit_test.dart` and
    // `add_transaction_sheet_test.dart` for that failure/recovery path
    // itself, exercised via a race the client-side guard can't see).
    expect(
      tester
          .widget<AppButton>(
            find.descendant(
              of: find.byType(AddTransactionSheet),
              matching: find.widgetWithText(AppButton, 'Withdraw'),
            ),
          )
          .onPressed,
      isNull,
    );
    // The sheet stayed open with the typed amount still there; the
    // balance underneath is unaffected either way.
    expect(find.text('€100,00'), findsOneWidget);

    await disposeTree(tester);
  });
}
