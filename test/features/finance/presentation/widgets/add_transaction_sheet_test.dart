import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/shared/widgets/app_amount_text.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_photo_picker.dart';
import 'package:twogether_app/features/attachments/data/attachment_files.dart';
import 'package:twogether_app/features/attachments/data/photo_picker.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/finance_failure.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/domain/usecases/add_transaction_use_case.dart';
import 'package:twogether_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:twogether_app/features/finance/presentation/bloc/add_transaction_state.dart';
import 'package:twogether_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:twogether_app/shared/widgets/app_button.dart';

import '../../../../support/haptics_recorder.dart';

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

  Future<void> pumpSheetOpener(
    WidgetTester tester, {
    AddTransactionPrefill? prefill,
  }) async {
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

      final List<String> haptics = recordHaptics(tester);
      await pumpSheetOpener(tester);

      for (final String key in ['6', '4', ',', '3', '0']) {
        await tester.tap(find.text(key));
        await tester.pump();
      }

      expect(
        find.byWidgetPredicate(
          (Widget w) => w is AppAmountText && w.text == '€64,30',
        ),
        findsOneWidget,
      );

      await tester.tap(find.text('Groceries'));
      await tester.pump();

      haptics.clear();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      // Saving is one haptic (success); the Save button's press is silent.
      expect(haptics, <String>['HapticFeedbackType.mediumImpact']);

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

  testWidgets(
    '"Add receipt" opens the source chooser and a picked photo shows as a '
    'thumbnail',
    (tester) async {
      await tester.runAsync(() async {
        final Directory tempDir = await Directory.systemTemp.createTemp(
          'add_transaction_sheet_receipts_',
        );
        getIt.unregister<AttachmentFiles>();
        getIt.registerLazySingleton<AttachmentFiles>(
          () => AttachmentFiles(dirProvider: () async => tempDir),
        );
      });

      await pumpSheetOpener(tester);
      expect(find.byType(Image), findsNothing);

      await tester.tap(find.byKey(const Key('addReceiptChip')));
      await tester.pumpAndSettle();
      expect(find.text('Take photo'), findsOneWidget);

      await tester.tap(find.text('Choose from library'));
      await tester.pump();
      // The photo is copied with real file IO, which can take well over a
      // second when the whole suite runs in parallel: wait for the
      // thumbnail (up to 10 s) instead of a fixed number of ticks.
      for (var i = 0; i < 200 && find.byType(Image).evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();

      final FakePhotoPicker picker = getIt<PhotoPicker>() as FakePhotoPicker;
      expect(picker.lastSource, ImageSource.gallery);
      expect(find.byType(Image), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets('hides the system "Settle up" category from the category chips', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await getIt<FinanceRepository>().addCategory(
        name: 'Groceries',
        icon: '🛒',
        color: '#FF8A65',
        kind: CategoryKind.expense,
      );
      await getIt<FinanceRepository>().addCategory(
        name: 'Settle up',
        icon: 'wallet',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );
    });

    await pumpSheetOpener(tester);

    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Settle up'), findsNothing);

    await disposeTree(tester);
  });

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
    await tester.ensureVisible(find.text('Note'));
    await tester.pump();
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

  testWidgets('a withdrawal rejected by the repository shows the SnackBar and '
      'leaves Save enabled again, instead of an unrecoverable spinner', (
    tester,
  ) async {
    // The client-side guard (`_exceedsFundBalance`) only knows the
    // fund's balance as of when the sheet opened — a one-shot load,
    // not a live subscription (see `AddTransactionCubit.
    // _loadFundBalance`'s doc comment for why) — so it can't catch
    // every case the repository itself still guards against (e.g. the
    // partner withdrawing at the same time from their own device).
    // Standing in for that race without actually racing two real
    // writes against the same in-test database (which the widget
    // tree's live subscriptions can't reliably observe — see
    // `fund_detail_screen_test.dart`'s `pumpDetail` doc comment on a
    // second real-DB write issued after the tree is already pumped
    // and subscribed), this swaps in a fake `AddTransactionUseCase`
    // that always throws `FinanceFailure('insufficient_funds')`,
    // leaving everything else (categories/funds/fund-balance) on the
    // real repository.
    getIt.unregister<AddTransactionUseCase>();
    getIt.registerFactory<AddTransactionUseCase>(
      () => _AlwaysInsufficientFunds(),
    );

    late Fund fund;
    await tester.runAsync(() async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      fund = await repository.createFund(name: 'Holiday', icon: '✈️');
      await repository.addTransaction(
        amount: 5000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: DateTime.now(),
      );
    });

    await pumpSheetOpener(
      tester,
      prefill: AddTransactionPrefill(
        fundId: fund.id,
        initialType: AddTransactionType.fund,
        fixedType: TransactionType.fundWithdrawal,
      ),
    );

    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.text('open')),
    );
    expect(find.text(l10n.availableBalance('€50,00')), findsOneWidget);

    // 40,00 — comfortably within the known (€50,00) balance, so the
    // guard doesn't block Save; the fake use case rejects it anyway.
    for (final String key in ['4', '0', ',', '0', '0']) {
      await tester.tap(find.text(key));
      await tester.pump();
    }
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.text('Save'));
    // Not `pumpAndSettle`: before this fix, `submit`'s failure replaced
    // `editing` with a separate `failure` state the sheet only ever
    // rendered as an indefinitely-animating spinner, which
    // `pumpAndSettle` would wait on forever. Bounded pumps are enough
    // for the fake use case's rejected Future and the SnackBar's
    // entrance animation to land.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l10n.insufficientFunds), findsOneWidget);
    // The amount is still there and Save is tappable again — the sheet
    // recovered instead of getting stuck.
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is AppAmountText && w.text == '€40,00',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed,
      isNotNull,
    );

    await disposeTree(tester);
  });
}

/// Stands in for a `FinanceFailure('insufficient_funds')` the real
/// repository would throw (see `drift_finance_repository_transactions.
/// dart`'s `addTransaction`) — used above to simulate a rejection the
/// sheet's client-side balance guard didn't see coming, without racing
/// two real writes against the same in-test database.
class _AlwaysInsufficientFunds implements AddTransactionUseCase {
  @override
  Future<Transaction> call({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    required DateTime occurredOn,
    int user1ShareBps = 5000,
    String? note,
    String? sourceItemId,
  }) => Future<Transaction>.error(const FinanceFailure('insufficient_funds'));
}
