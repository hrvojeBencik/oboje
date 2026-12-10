import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/util/money.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/attachments/domain/repositories/attachments_repository.dart';
import 'package:oboje_app/shared/widgets/app_amount_numpad.dart';
import 'package:oboje_app/shared/widgets/app_amount_text.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart'
    show AttachmentParent, CategoryKind, Frequency, Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_photo_picker.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';
import 'package:oboje_app/features/attachments/data/attachment_files.dart';
import 'package:oboje_app/features/attachments/data/photo_picker.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/fund.dart';
import 'package:oboje_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/finance_failure.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/domain/usecases/add_transaction_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_state.dart';
import 'package:oboje_app/features/finance/presentation/widgets/add_transaction_sheet.dart';
import 'package:oboje_app/features/finance/presentation/widgets/transaction_pickers.dart'
    show isSameDay;
import 'package:oboje_app/shared/widgets/app_button.dart';
import 'package:oboje_app/shared/widgets/app_picker_row.dart';

import '../../../../support/haptics_recorder.dart';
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

  // See `quick_add_item_sheet_test.dart` for why the tree is disposed
  // explicitly (drift's own cleanup `Timer` on stream cancellation).
  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  // A phone-sized surface (the sheet is full height, so it needs a real
  // screen to lay out against).
  void usePhoneSurface(
    WidgetTester tester, {
    Size size = const Size(393, 852),
  }) {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpSheetOpener(
    WidgetTester tester, {
    AddTransactionPrefill? prefill,
    bool? initialScanFromCamera,
    Size size = const Size(393, 852),
    double textScale = 1,
  }) async {
    usePhoneSurface(tester, size: size);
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
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showAddTransactionSheet(
                  context,
                  prefill: prefill,
                  initialScanFromCamera: initialScanFromCamera,
                ),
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

  Future<Category> seedCategory(
    WidgetTester tester,
    String name, {
    CategoryKind kind = CategoryKind.expense,
    String icon = 'cart',
  }) async {
    late Category category;
    await tester.runAsync(() async {
      category = await getIt<FinanceRepository>().addCategory(
        name: name,
        icon: icon,
        color: '#FF8A65',
        kind: kind,
      );
    });
    return category;
  }

  Future<List<Transaction>> savedTransactions(WidgetTester tester) async {
    List<Transaction> transactions = const <Transaction>[];
    await tester.runAsync(() async {
      transactions = await getIt<FinanceRepository>().watchTransactions().first;
    });
    return transactions;
  }

  Future<void> typeKeys(WidgetTester tester, List<String> keys) async {
    for (final String key in keys) {
      final Finder numpad = find.byType(AppAmountNumpad);
      await tester.tap(
        key == 'backspace'
            ? find.descendant(
                of: numpad,
                matching: find.byIcon(Icons.backspace_outlined),
              )
            : find.descendant(of: numpad, matching: find.text(key)),
      );
      await tester.pump();
    }
  }

  Finder amountText(String text) => find.byWidgetPredicate(
    (Widget w) => w is AppAmountText && w.text == text,
  );

  Finder primaryButton(String label) => find.descendant(
    of: find.byType(AddTransactionSheet),
    matching: find.widgetWithText(AppButton, label),
  );

  AppButton button(WidgetTester tester, String label) =>
      tester.widget<AppButton>(primaryButton(label));

  Future<void> tapChip(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Finder inChip(String key, String text) =>
      find.descendant(of: find.byKey(Key(key)), matching: find.text(text));

  testWidgets('typing 64,30, picking Rent and saving creates the transaction', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    final Category rent = await seedCategory(tester, 'Rent');

    final List<String> haptics = recordHaptics(tester);
    await pumpSheetOpener(tester);

    await typeKeys(tester, ['6', '4', ',', '3', '0']);
    expect(amountText('€64,30'), findsOneWidget);

    await tapChip(tester, 'categoryChip');
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(inChip('categoryChip', 'Rent'), findsOneWidget);

    haptics.clear();
    await tester.tap(primaryButton('Add expense'));
    await tester.pumpAndSettle();

    // Saving is one haptic (success); the Save button's press is silent.
    expect(haptics, <String>['HapticFeedbackType.mediumImpact']);
    expect(find.text('open'), findsOneWidget);
    expect(find.byType(AddTransactionSheet), findsNothing);

    final List<Transaction> transactions = await savedTransactions(tester);
    expect(transactions, hasLength(1));
    expect(transactions.single.amount, 6430);
    expect(transactions.single.categoryId, rent.id);
    expect(transactions.single.user1ShareBps, 5000);

    await disposeTree(tester);
  });

  testWidgets('starts on defaults: last-used category, You, Today', (
    tester,
  ) async {
    final Category groceries = await seedCategory(tester, 'Groceries');
    final Category rent = await seedCategory(tester, 'Rent');
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      await repo.addTransaction(
        amount: 1000,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await repo.addTransaction(
        amount: 2000,
        type: TransactionType.expense,
        categoryId: rent.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpSheetOpener(tester);

    expect(
      inChip('categoryChip', 'Rent'),
      findsOneWidget,
      reason: 'Rent was used last, even though Groceries sorts first',
    );
    expect(find.text('Paid by you'), findsOneWidget);
    expect(find.byKey(const Key('splitChip')), findsNothing);
    expect(find.text('Today'), findsOneWidget);
    expect(find.byKey(const Key('amountPlaceholder')), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('falls back to the first category when none was used yet', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await seedCategory(tester, 'Rent');
    await pumpSheetOpener(tester);

    expect(inChip('categoryChip', 'Groceries'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('Save stays disabled until the amount is above zero', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);

    expect(button(tester, 'Add expense').onPressed, isNull);
    await typeKeys(tester, ['0']);
    expect(button(tester, 'Add expense').onPressed, isNull);
    await typeKeys(tester, ['6']);
    expect(button(tester, 'Add expense').onPressed, isNotNull);
    await typeKeys(tester, ['backspace']);
    expect(button(tester, 'Add expense').onPressed, isNull);

    await disposeTree(tester);
  });

  testWidgets('Save stays disabled without a category to save into', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    await typeKeys(tester, ['6']);
    expect(button(tester, 'Add expense').onPressed, isNull);
    expect(find.text('Choose a category'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('long-pressing backspace clears the amount', (tester) async {
    await pumpSheetOpener(tester);

    await typeKeys(tester, ['1', '2', '3']);
    expect(amountText('€123'), findsOneWidget);
    await tester.longPress(find.byIcon(Icons.backspace_outlined));
    await tester.pump();
    expect(find.byKey(const Key('amountPlaceholder')), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('a 0-decimal currency has no decimal key and whole amounts', (
    tester,
  ) async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'JPY',
      user1Id: 'u1',
    );
    await pumpSheetOpener(tester);

    expect(
      find.descendant(
        of: find.byType(AppAmountNumpad),
        matching: find.text(','),
      ),
      findsNothing,
    );
    await typeKeys(tester, ['5', '0', '0']);
    expect(amountText('¥500'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('a 3-decimal currency keeps three decimals', (tester) async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'KWD',
      user1Id: 'u1',
    );
    await pumpSheetOpener(tester);

    await typeKeys(tester, ['1', ',', '2', '3', '4', '5']);
    expect(
      amountText(formatAmountInput('1,234', currency: 'KWD')!),
      findsOneWidget,
    );

    await disposeTree(tester);
  });

  testWidgets('a leading decimal key reads as 0,', (tester) async {
    await pumpSheetOpener(tester);

    await typeKeys(tester, [',', '5']);
    expect(amountText('€0,5'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('the amount is read out with the currency name', (tester) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await pumpSheetOpener(tester);

    expect(find.bySemanticsLabel('Amount, zero Euro'), findsOneWidget);
    await typeKeys(tester, ['4', '2', ',', '8']);
    expect(
      find.bySemanticsLabel('Amount, 42 Euro and 80 cents'),
      findsOneWidget,
    );

    handle.dispose();
    await disposeTree(tester);
  });

  testWidgets('the title field swaps the numpad for the keyboard and back', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);

    expect(find.byType(AppAmountNumpad), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
      isFalse,
      reason: 'nothing is pre-focused, so the keyboard stays closed',
    );

    await tester.tap(find.byKey(const Key('transactionTitleField')));
    await tester.pumpAndSettle();
    expect(find.byType(AppAmountNumpad), findsNothing);
    await tester.enterText(
      find.byKey(const Key('transactionTitleField')),
      'Dinner',
    );
    await tester.pump();

    // The amount takes the numpad back.
    await tester.tap(find.byKey(const Key('amountPlaceholder')));
    await tester.pumpAndSettle();
    expect(find.byType(AppAmountNumpad), findsOneWidget);

    await typeKeys(tester, ['9']);
    await tester.tap(primaryButton('Add expense'));
    await tester.pumpAndSettle();

    final List<Transaction> transactions = await savedTransactions(tester);
    expect(transactions.single.note, 'Dinner');
    expect(transactions.single.amount, 900);

    await disposeTree(tester);
  });

  testWidgets('the Paid by and Date pickers set their chips', (tester) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);
    await typeKeys(tester, ['8']);

    await tapChip(tester, 'paidByChip');
    await tester.tap(find.text('Former partner'));
    await tester.pumpAndSettle();
    expect(find.text('Paid by Former partner'), findsOneWidget);

    await tapChip(tester, 'dateChip');
    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();
    expect(inChip('dateChip', 'Yesterday'), findsOneWidget);

    // There is no split chip at all.
    await tapChip(tester, 'paidByChip');
    await tester.tap(find.text('Shared'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('splitChip')), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('Repeat starts on Never and saving then creates no rule', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);
    await typeKeys(tester, ['8']);

    expect(inChip('repeatChip', 'Repeat'), findsOneWidget);

    await tester.tap(primaryButton('Add expense'));
    await tester.pumpAndSettle();

    expect(await savedTransactions(tester), hasLength(1));
    late List<RecurringRule> rules;
    await tester.runAsync(() async {
      rules = await getIt<FinanceRepository>().watchRules().first;
    });
    expect(rules, isEmpty);

    await disposeTree(tester);
  });

  testWidgets('choosing Monthly saves the rule and exactly one transaction '
      'for the chosen day', (tester) async {
    final Category groceries = await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);
    await typeKeys(tester, ['8']);

    await tapChip(tester, 'repeatChip');
    await tester.tap(find.byKey(const Key('repeatOption_monthly')));
    await tester.pumpAndSettle();
    expect(inChip('repeatChip', 'Every month'), findsOneWidget);

    await tapChip(tester, 'dateChip');
    await tester.tap(find.text('Yesterday'));
    await tester.pumpAndSettle();

    await tester.tap(primaryButton('Add expense'));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionSheet), findsNothing);

    final List<Transaction> transactions = await savedTransactions(tester);
    late List<RecurringRule> rules;
    await tester.runAsync(() async {
      rules = await getIt<FinanceRepository>().watchRules().first;
    });
    final DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));
    expect(rules, hasLength(1));
    expect(rules.single.frequency, Frequency.monthly);
    expect(rules.single.amount, 800);
    expect(rules.single.categoryId, groceries.id);
    expect(rules.single.nextRunOn.isAfter(DateTime.now()), isTrue);
    expect(transactions, hasLength(1));
    expect(transactions.single.recurringRuleId, rules.single.id);
    expect(isSameDay(transactions.single.occurredOn, yesterday), isTrue);

    await disposeTree(tester);
  });

  testWidgets('Repeat is offered for new transactions only, never for edits '
      'or withdrawals', (tester) async {
    final Category groceries = await seedCategory(tester, 'Groceries');
    late Transaction existing;
    await tester.runAsync(() async {
      existing = await getIt<FinanceRepository>().addTransaction(
        amount: 1250,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpSheetOpener(
      tester,
      prefill: AddTransactionPrefill.existing(existing),
    );
    expect(find.byKey(const Key('repeatChip')), findsNothing);
    await disposeTree(tester);

    await pumpSheetOpener(
      tester,
      prefill: const AddTransactionPrefill(
        initialType: AddTransactionType.fund,
        fixedType: TransactionType.fundWithdrawal,
      ),
    );
    expect(find.byKey(const Key('repeatChip')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('the date picker offers a calendar for other days', (
    tester,
  ) async {
    await pumpSheetOpener(tester);

    await tapChip(tester, 'dateChip');
    await tester.tap(find.byKey(const Key('pickDateRow')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets(
    '"Add receipt" opens the source chooser and a picked photo shows as a '
    'thumbnail',
    (tester) async {
      usePlus(plus: true);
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

      await tapChip(tester, 'addReceiptChip');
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

  group('scan receipt', () {
    Future<void> useTempAttachments(WidgetTester tester) =>
        tester.runAsync(() async {
          final Directory tempDir = await Directory.systemTemp.createTemp(
            'add_transaction_sheet_scan_',
          );
          getIt.unregister<AttachmentFiles>();
          getIt.registerLazySingleton<AttachmentFiles>(
            () => AttachmentFiles(dirProvider: () async => tempDir),
          );
        });

    Future<void> scanAndWait(WidgetTester tester) async {
      await tapChip(tester, 'scanReceiptChip');
      expect(find.text('Take photo'), findsOneWidget);
      await tester.tap(find.text('Take photo'));
      await tester.pump();
      for (
        var i = 0;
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
    }

    testWidgets('fills the amount and date from the receipt', (tester) async {
      usePlus(plus: true);
      await useTempAttachments(tester);
      final DateTime today = DateTime.now();
      final String d = today.day.toString().padLeft(2, '0');
      final String m = today.month.toString().padLeft(2, '0');
      (getIt<TextRecognizer>() as FakeTextRecognizer).lines = <RecognizedLine>[
        const RecognizedLine('ZA PLATITI 12,50 EUR'),
        RecognizedLine('$d.$m.${today.year}. 12:30'),
      ];
      await pumpSheetOpener(tester);

      await scanAndWait(tester);

      expect(amountText('€12,50'), findsOneWidget);
      expect(inChip('dateChip', 'Today'), findsOneWidget);
      expect(find.byKey(const Key('receiptScanBanner')), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(
        (getIt<PhotoPicker>() as FakePhotoPicker).lastSource,
        ImageSource.camera,
      );

      await disposeTree(tester);
    });

    testWidgets('no total found: hint, empty amount, photo kept', (
      tester,
    ) async {
      usePlus(plus: true);
      await useTempAttachments(tester);
      (getIt<TextRecognizer>() as FakeTextRecognizer).lines = <RecognizedLine>[
        const RecognizedLine('Hvala na posjetu'),
      ];
      await pumpSheetOpener(tester);

      await scanAndWait(tester);

      final AppLocalizations l10n = AppLocalizations.of(
        tester.element(find.byType(AddTransactionSheet)),
      );
      expect(find.text(l10n.scanReceiptNoTotal), findsOneWidget);
      expect(find.byKey(const Key('amountPlaceholder')), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);

      await disposeTree(tester);
    });

    testWidgets('without Plus the paywall opens instead of the chooser', (
      tester,
    ) async {
      usePlus(plus: false);
      await pumpSheetOpener(tester);

      await tapChip(tester, 'scanReceiptChip');

      expect(find.byKey(const Key('plusHeroTitle')), findsOneWidget);
      expect(find.text('Take photo'), findsNothing);

      await disposeTree(tester);
    });

    testWidgets('is not offered when editing or for income', (tester) async {
      await pumpSheetOpener(tester);
      expect(find.byKey(const Key('scanReceiptChip')), findsOneWidget);
      await tester.tap(find.text('Income'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('scanReceiptChip')), findsNothing);
      await disposeTree(tester);
    });

    testWidgets('Save is disabled while a scan is running', (tester) async {
      usePlus(plus: true);
      await seedCategory(tester, 'Groceries');
      final ocrCompleter = Completer<List<RecognizedLine>>();
      getIt.unregister<TextRecognizer>();
      getIt.registerSingleton<TextRecognizer>(
        _PausedTextRecognizer(ocrCompleter),
      );

      await pumpSheetOpener(tester);
      await typeKeys(tester, ['5']);
      expect(button(tester, 'Add expense').onPressed, isNotNull);

      await tapChip(tester, 'scanReceiptChip');
      await tester.tap(find.text('Take photo'));
      // Let the chooser bottom sheet close and FakePhotoPicker's real file IO
      // finish so the cubit enters `scanning: true`.
      for (
        var i = 0;
        i < 100 && button(tester, 'Add expense').onPressed != null;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(button(tester, 'Add expense').onPressed, isNull);

      ocrCompleter.complete(const [RecognizedLine('TOTAL 12,50')]);
      for (
        var i = 0;
        i < 100 && button(tester, 'Add expense').onPressed == null;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(button(tester, 'Add expense').onPressed, isNotNull);

      await disposeTree(tester);
    });

    testWidgets(
      'dismissing without saving inserts no attachments and deletes temp file',
      (tester) async {
        usePlus(plus: true);
        await useTempAttachments(tester);
        (getIt<TextRecognizer>() as FakeTextRecognizer).lines =
            const <RecognizedLine>[RecognizedLine('ZA PLATITI 12,50 EUR')];
        await pumpSheetOpener(tester);

        await scanAndWait(tester);
        final String tempPath =
            (getIt<TextRecognizer>() as FakeTextRecognizer).lastPath!;
        expect(File(tempPath).existsSync(), isTrue);

        // No rows inserted into Drift before Save.
        final List<AttachmentRow> beforeClose =
            await tester.runAsync(
                  () => getIt<AppDatabase>()
                      .select(getIt<AppDatabase>().attachments)
                      .get(),
                )
                as List<AttachmentRow>;
        expect(beforeClose, isEmpty);

        await tester.tap(find.byKey(const Key('closeTransactionButton')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        for (var i = 0; i < 100 && File(tempPath).existsSync(); i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump();
        }

        final List<AttachmentRow> afterClose =
            await tester.runAsync(
                  () => getIt<AppDatabase>()
                      .select(getIt<AppDatabase>().attachments)
                      .get(),
                )
                as List<AttachmentRow>;
        expect(afterClose, isEmpty);
        expect(File(tempPath).existsSync(), isFalse);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'if attaching a receipt fails on save, the expense stays and the user is told',
      (tester) async {
        usePlus(plus: true);
        await seedCategory(tester, 'Groceries');
        final AttachmentsRepository realAttachments =
            getIt<AttachmentsRepository>();
        getIt.unregister<AttachmentsRepository>();
        getIt.registerSingleton<AttachmentsRepository>(
          _FailingAddFromFileAttachments(realAttachments),
        );
        (getIt<TextRecognizer>() as FakeTextRecognizer).lines =
            const <RecognizedLine>[RecognizedLine('ZA PLATITI 12,50 EUR')];

        await pumpSheetOpener(tester);
        await scanAndWait(tester);

        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(AddTransactionSheet)),
        );

        await tester.tap(primaryButton('Add expense'));
        for (
          var i = 0;
          i < 100 && find.byType(AddTransactionSheet).evaluate().isNotEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpAndSettle();

        expect(find.byType(AddTransactionSheet), findsNothing);
        expect(find.text(l10n.receiptAttachFailed), findsOneWidget);
        final List<Transaction> txns = await savedTransactions(tester);
        expect(txns, hasLength(1));
        expect(txns.single.amount, 1250);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'initialScanFromCamera picker error surfaces inline error instead of unhandled exception',
      (tester) async {
        getIt.unregister<PhotoPicker>();
        getIt.registerSingleton<PhotoPicker>(_ThrowingSheetPhotoPicker());

        await pumpSheetOpener(tester, initialScanFromCamera: true);

        final AppLocalizations l10n = AppLocalizations.of(
          tester.element(find.byType(AddTransactionSheet)),
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('transactionError')), findsOneWidget);
        expect(find.text(l10n.genericError), findsOneWidget);

        await disposeTree(tester);
      },
    );

    testWidgets(
      'switching to Income hides the receipt scan banner',
      (tester) async {
        usePlus(plus: true);
        (getIt<TextRecognizer>() as FakeTextRecognizer).lines =
            const <RecognizedLine>[RecognizedLine('ZA PLATITI 12,50 EUR')];
        await pumpSheetOpener(tester);

        await scanAndWait(tester);
        expect(find.byKey(const Key('receiptScanBanner')), findsOneWidget);

        await tester.tap(find.text('Income'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('receiptScanBanner')), findsNothing);

        await disposeTree(tester);
      },
    );
  });

  testWidgets('hides the system "Settle up" category from the picker', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await seedCategory(tester, 'Settle up', icon: 'wallet');

    await pumpSheetOpener(tester);
    await tapChip(tester, 'categoryChip');

    expect(find.text('Groceries'), findsWidgets);
    expect(find.text('Settle up'), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('on their own there is no Paid by and the expense is saved as '
      'the user', (tester) async {
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: null,
      currency: 'EUR',
      user1Id: 'u1',
    );
    await seedCategory(tester, 'Rent');
    await pumpSheetOpener(tester);

    expect(find.byKey(const Key('paidByChip')), findsNothing);

    await typeKeys(tester, ['9']);
    await tester.tap(primaryButton('Add expense'));
    await tester.pumpAndSettle();

    final List<Transaction> transactions = await savedTransactions(tester);
    expect(transactions.single.paidBy, Payer.user1);

    await disposeTree(tester);
  });

  testWidgets('switching to Fund hides Paid by and offers the funds', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      await repo.createFund(name: 'Holiday', icon: 'plane');
      await repo.createFund(name: 'Car', icon: 'car');
    });

    await pumpSheetOpener(tester);
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.text('open')),
    );
    expect(find.byKey(const Key('paidByChip')), findsOneWidget);

    await tester.tap(find.text(l10n.typeFund));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('paidByChip')), findsNothing);
    expect(find.text('Choose a fund'), findsOneWidget);

    await tapChip(tester, 'fundChip');
    await tester.tap(find.text('Holiday'));
    await tester.pumpAndSettle();
    await typeKeys(tester, ['5']);
    expect(button(tester, 'Add to fund').onPressed, isNotNull);

    await disposeTree(tester);
  });

  testWidgets('fund picker rows and the chip show the fund emoji', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final FinanceRepository repo = getIt<FinanceRepository>();
      await repo.createFund(name: 'Lisbon', icon: '✈️');
      await repo.createFund(name: 'Savings', icon: 'piggy-bank');
    });

    await pumpSheetOpener(tester);
    final AppLocalizations l10n = AppLocalizations.of(
      tester.element(find.text('open')),
    );
    await tester.tap(find.text(l10n.typeFund));
    await tester.pumpAndSettle();
    await tapChip(tester, 'fundChip');

    Finder rowOf(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byType(AppPickerRow),
    );
    // The emoji fund shows its emoji; the piggy fund keeps the piggy icon.
    expect(
      find.descendant(of: rowOf('Lisbon'), matching: find.text('✈️')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: rowOf('Savings'),
        matching: find.byIcon(Icons.savings_outlined),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Lisbon'));
    await tester.pumpAndSettle();
    expect(inChip('fundChip', 'Lisbon'), findsOneWidget);
    expect(inChip('fundChip', '✈️'), findsOneWidget);

    await tapChip(tester, 'fundChip');
    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(inChip('fundChip', 'Savings'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('fundChip')),
        matching: find.byIcon(Icons.savings_outlined),
      ),
      findsOneWidget,
    );

    await disposeTree(tester);
  });

  testWidgets('editing pre-fills every field and can delete', (tester) async {
    final Category groceries = await seedCategory(tester, 'Groceries');
    late Transaction existing;
    await tester.runAsync(() async {
      existing = await getIt<FinanceRepository>().addTransaction(
        amount: 1250,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now().subtract(const Duration(days: 1)),
        note: 'Dinner',
      );
    });

    await pumpSheetOpener(
      tester,
      prefill: AddTransactionPrefill.existing(existing),
    );

    expect(amountText('€12,50'), findsOneWidget);
    expect(find.text('Dinner'), findsOneWidget);
    expect(inChip('dateChip', 'Yesterday'), findsOneWidget);
    expect(inChip('categoryChip', 'Groceries'), findsOneWidget);
    expect(find.byType(AppAmountNumpad), findsOneWidget);
    expect(button(tester, 'Save changes').onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('deleteTransactionButton')));
    await tester.pumpAndSettle();
    expect(find.text('Delete this transaction?'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Delete transaction'));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsNothing);
    expect(await savedTransactions(tester), isEmpty);

    await disposeTree(tester);
  });

  testWidgets('a new transaction has no delete action', (tester) async {
    await pumpSheetOpener(tester);
    expect(find.byKey(const Key('deleteTransactionButton')), findsNothing);
    await disposeTree(tester);
  });

  testWidgets('editing an amount and saving updates the transaction', (
    tester,
  ) async {
    final Category groceries = await seedCategory(tester, 'Groceries');
    late Transaction existing;
    await tester.runAsync(() async {
      existing = await getIt<FinanceRepository>().addTransaction(
        amount: 1250,
        type: TransactionType.expense,
        categoryId: groceries.id,
        paidBy: Payer.user1,
        occurredOn: DateTime.now(),
      );
    });

    await pumpSheetOpener(
      tester,
      prefill: AddTransactionPrefill.existing(existing),
    );
    await typeKeys(tester, ['backspace', 'backspace']);
    await tester.tap(primaryButton('Save changes'));
    await tester.pumpAndSettle();

    final List<Transaction> transactions = await savedTransactions(tester);
    expect(transactions.single.amount, 1200);

    await disposeTree(tester);
  });

  testWidgets('an untouched sheet closes without asking', (tester) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);

    await tester.tap(find.byKey(const Key('closeTransactionButton')));
    await tester.pumpAndSettle();

    expect(find.text('Discard this expense?'), findsNothing);
    expect(find.byType(AddTransactionSheet), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('swiping a dirty sheet asks, and keeping it springs back', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);
    await typeKeys(tester, ['6']);
    final double rest = tester
        .getTopLeft(find.byKey(const Key('appSheetSurface')))
        .dy;

    await tester.fling(
      find.byKey(const Key('appSheetGrabber')),
      const Offset(0, 100),
      2000,
    );
    await tester.pumpAndSettle();

    expect(find.text('Discard this expense?'), findsOneWidget);
    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.byType(AddTransactionSheet), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('appSheetSurface'))).dy,
      closeTo(rest, 0.5),
    );
    expect(await savedTransactions(tester), isEmpty);

    await disposeTree(tester);
  });

  testWidgets('swiping an untouched sheet down just closes it', (tester) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);

    await tester.fling(
      find.byKey(const Key('appSheetGrabber')),
      const Offset(0, 100),
      2000,
    );
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsNothing);

    await disposeTree(tester);
  });

  testWidgets('the close button dismisses without saving', (tester) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester);
    await typeKeys(tester, ['6']);

    await tester.tap(find.byKey(const Key('closeTransactionButton')));
    await tester.pumpAndSettle();
    // Something was typed, so closing asks first.
    expect(find.text('Discard this expense?'), findsOneWidget);
    await tester.tap(find.text('Discard'));
    await tester.pumpAndSettle();

    expect(find.byType(AddTransactionSheet), findsNothing);
    expect(await savedTransactions(tester), isEmpty);

    await disposeTree(tester);
  });

  testWidgets('has no overflow at text scale 2.0 on a 360x640 screen', (
    tester,
  ) async {
    await seedCategory(tester, 'Groceries');
    await pumpSheetOpener(tester, size: const Size(360, 640), textScale: 2);
    await typeKeys(tester, ['1', '2', '3', '4', '5', '6', '7', ',', '8', '9']);

    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(primaryButton('Add expense')).bottom,
      lessThanOrEqualTo(640),
    );

    // The keyboard for the title field takes space too.
    await tester.tap(find.byKey(const Key('transactionTitleField')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 3);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getRect(primaryButton('Add expense')).bottom,
      lessThanOrEqualTo(640 - 270),
    );

    await disposeTree(tester);
  });

  testWidgets('a withdrawal rejected by the repository shows an inline '
      'message with the error haptic and leaves Save enabled again', (
    tester,
  ) async {
    // The client-side guard only knows the balance from when the sheet
    // opened, so it can't catch every case the repository guards against
    // (e.g. the partner withdrawing at the same time). A fake use case
    // that always throws `FinanceFailure('insufficient_funds')` stands in
    // for that race.
    getIt.unregister<AddTransactionUseCase>();
    getIt.registerFactory<AddTransactionUseCase>(
      () => _AlwaysInsufficientFunds(),
    );

    late Fund fund;
    await tester.runAsync(() async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      fund = await repository.createFund(name: 'Holiday', icon: 'plane');
      await repository.addTransaction(
        amount: 5000,
        type: TransactionType.fundDeposit,
        fundId: fund.id,
        paidBy: Payer.shared,
        occurredOn: DateTime.now(),
      );
    });

    final List<String> haptics = recordHaptics(tester);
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

    await typeKeys(tester, ['4', '0', ',', '0', '0']);
    expect(button(tester, 'Withdraw').onPressed, isNotNull);

    haptics.clear();
    await tester.tap(primaryButton('Withdraw'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l10n.insufficientFunds), findsOneWidget);
    expect(haptics, <String>['HapticFeedbackType.heavyImpact']);
    expect(find.byType(AddTransactionSheet), findsOneWidget);
    expect(amountText('€40,00'), findsOneWidget);
    expect(button(tester, 'Withdraw').onPressed, isNotNull);

    // Typing again clears the message.
    await typeKeys(tester, ['backspace']);
    expect(find.text(l10n.insufficientFunds), findsNothing);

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
    Frequency? repeat,
  }) => Future<Transaction>.error(const FinanceFailure('insufficient_funds'));
}

class _PausedTextRecognizer implements TextRecognizer {
  _PausedTextRecognizer(this.completer);

  final Completer<List<RecognizedLine>> completer;

  @override
  Future<List<RecognizedLine>> recognize(String imagePath) => completer.future;
}

class _ThrowingSheetPhotoPicker implements PhotoPicker {
  @override
  Future<XFile?> pick(ImageSource source, {bool forScan = false}) =>
      Future<XFile?>.error(StateError('camera permission denied'));
}

class _FailingAddFromFileAttachments implements AttachmentsRepository {
  _FailingAddFromFileAttachments(this._delegate);

  final AttachmentsRepository _delegate;

  @override
  Stream<List<Attachment>> watchForItem(String itemId) =>
      _delegate.watchForItem(itemId);

  @override
  Stream<List<Attachment>> watchForTransaction(String transactionId) =>
      _delegate.watchForTransaction(transactionId);

  @override
  Future<Attachment?> addFromPicker(
    String itemId, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  }) => _delegate.addFromPicker(
    itemId,
    fromCamera: fromCamera,
    parentType: parentType,
  );

  @override
  Future<Attachment> addFromFile(
    String parentId,
    XFile photo, {
    required bool fromCamera,
    AttachmentParent parentType = AttachmentParent.listItem,
  }) => Future<Attachment>.error(StateError('attach failed'));

  @override
  Future<void> reparentTransactionAttachments(
    String fromTransactionId,
    String toTransactionId,
  ) => _delegate.reparentTransactionAttachments(
    fromTransactionId,
    toTransactionId,
  );

  @override
  Future<void> removeAllForTransaction(String transactionId) =>
      _delegate.removeAllForTransaction(transactionId);

  @override
  Future<void> remove(String id) => _delegate.remove(id);

  @override
  Future<File?> fileFor(Attachment attachment) => _delegate.fileFor(attachment);
}
