import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_photo_picker.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/attachments/data/photo_picker.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/core/testing/fake_scan_feedback_repository.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/scan_feedback.dart';
import 'package:oboje_app/features/scan/domain/scan_feedback_repository.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';
import 'package:oboje_app/features/scan/presentation/widgets/scan_feedback_prompt.dart';
import 'package:oboje_app/features/scan/presentation/widgets/scan_list_review_sheet.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';

import '../../../../support/plus_test_support.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
    );
    usePlus(plus: true);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<ShoppingList> seedList(WidgetTester tester, String name) async {
    late ShoppingList list;
    await tester.runAsync(() async {
      list = await getIt<ListsRepository>().createList(
        name: name,
        type: ListType.simple,
      );
    });
    return list;
  }

  Future<XFile> makeTempFile(WidgetTester tester) async {
    late XFile file;
    await tester.runAsync(() async {
      final Directory dir = await Directory.systemTemp.createTemp(
        'scan_review_sheet_test_',
      );
      final File f = File('${dir.path}/paper.jpg');
      await f.writeAsBytes(<int>[1, 2, 3]);
      file = XFile(f.path);
    });
    return file;
  }

  Future<void> pumpSheetOpener(
    WidgetTester tester, {
    required ShoppingList list,
    required XFile picked,
    ThemeData? theme,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.dark,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showScanListReviewSheet(
                  context,
                  listId: list.id,
                  listName: list.name,
                  picked: picked,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    for (
      int i = 0;
      i < 100 && find.byKey(const Key('scanListReading')).evaluate().isNotEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows editable rows with checkboxes on, unticking updates count, '
    'adding saves checked edited items in order and deletes temp photo',
    (tester) async {
      final ShoppingList list = await seedList(tester, 'Groceries');
      final XFile photo = await makeTempFile(tester);
      (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [
        RecognizedLine('Groceries'),
        RecognizedLine('- Milk'),
        RecognizedLine('- Bread'),
        RecognizedLine('- 2 kg flour'),
      ];

      await pumpSheetOpener(tester, list: list, picked: photo);

      // Temp photo is deleted immediately after recognition.
      expect(File(photo.path).existsSync(), isFalse);

      expect(find.text('Items found'), findsOneWidget);
      expect(find.text('Add 3 items'), findsOneWidget);

      // Edit first row and untick second row.
      await tester.enterText(
        find.byKey(const Key('scanListItemField_0')),
        'Oat milk',
      );
      await tester.pump();

      await tester.tap(find.byKey(const Key('scanListItemCheck_1')));
      await tester.pumpAndSettle();
      expect(find.text('Add 2 items'), findsOneWidget);

      // Add selected items.
      await tester.tap(find.byKey(const Key('scanListAddButton')));
      await tester.pumpAndSettle();

      expect(find.byType(ScanListReviewSheet), findsNothing);

      late List<ListItem> saved;
      await tester.runAsync(() async {
        saved = await getIt<ListsRepository>().watchItems(list.id).first;
      });
      expect(saved.map((ListItem i) => i.text), <String>[
        'Oat milk',
        '2 kg flour',
      ]);

      await disposeTree(tester);
    },
  );

  testWidgets('unticking every item disables the add button', (tester) async {
    final ShoppingList list = await seedList(tester, 'Groceries');
    final XFile photo = await makeTempFile(tester);
    (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [
      RecognizedLine('Milk'),
    ];

    await pumpSheetOpener(
      tester,
      list: list,
      picked: photo,
      theme: AppTheme.light,
    );

    expect(find.text('Add 1 item'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.byKey(const Key('scanListAddButton')))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const Key('scanListItemCheck_0')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<AppButton>(find.byKey(const Key('scanListAddButton')))
          .onPressed,
      isNull,
    );

    await disposeTree(tester);
  });

  testWidgets('empty result shows friendly hint and lets user scan again', (
    tester,
  ) async {
    final ShoppingList list = await seedList(tester, 'Groceries');
    final XFile photo = await makeTempFile(tester);
    final FakeTextRecognizer recognizer =
        getIt<TextRecognizer>() as FakeTextRecognizer;
    recognizer.lines = const <RecognizedLine>[];

    await pumpSheetOpener(tester, list: list, picked: photo);

    expect(find.byKey(const Key('scanListEmptyMessage')), findsOneWidget);
    expect(File(photo.path).existsSync(), isFalse);

    // Retry with a readable photo.
    recognizer.lines = const <RecognizedLine>[RecognizedLine('Apples')];
    await tester.tap(find.byKey(const Key('scanListRetryButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take photo'));
    await tester.pump();
    for (
      int i = 0;
      i < 100 && find.byKey(const Key('scanListAddButton')).evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.text('Add 1 item'), findsOneWidget);
    expect(
      (getIt<PhotoPicker>() as FakePhotoPicker).lastSource,
      ImageSource.camera,
    );
    expect((getIt<PhotoPicker>() as FakePhotoPicker).lastForScan, isTrue);

    await disposeTree(tester);
  });

  testWidgets('rapid double-tap on showScanListFlow opens only one chooser', (
    tester,
  ) async {
    final ShoppingList list = await seedList(tester, 'Groceries');
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  showScanListFlow(
                    context,
                    listId: list.id,
                    listName: list.name,
                  );
                  showScanListFlow(
                    context,
                    listId: list.id,
                    listName: list.name,
                  );
                },
                child: const Text('scan'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('scan'));
    await tester.pumpAndSettle();

    expect(find.text('Take photo'), findsOneWidget);

    await disposeTree(tester);
  });

  testWidgets('asks to rate the result and saves it as a list scan', (
    tester,
  ) async {
    final ShoppingList list = await seedList(tester, 'Groceries');
    final XFile photo = await makeTempFile(tester);
    (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [
      RecognizedLine('Milk'),
      RecognizedLine('Bread'),
    ];

    await pumpSheetOpener(tester, list: list, picked: photo);
    expect(find.byType(ScanFeedbackPrompt), findsOneWidget);

    await tester.tap(find.byKey(const Key('scanFeedbackDown')));
    await tester.pumpAndSettle();

    final ScanFeedback row =
        (getIt<ScanFeedbackRepository>() as FakeScanFeedbackRepository)
            .rows
            .values
            .single;
    expect(row.kind, ScanKind.list);
    expect(row.rating, ScanRating.down);
    expect(row.outcome, 'found');
    expect(row.items, 2);

    await disposeTree(tester);
  });

  testWidgets('a photo with nothing found can be rated too', (tester) async {
    final ShoppingList list = await seedList(tester, 'Groceries');
    final XFile photo = await makeTempFile(tester);
    (getIt<TextRecognizer>() as FakeTextRecognizer).lines = const [];

    await pumpSheetOpener(tester, list: list, picked: photo);
    expect(find.byKey(const Key('scanListEmptyMessage')), findsOneWidget);

    await tester.tap(find.byKey(const Key('scanFeedbackDown')));
    await tester.pumpAndSettle();

    final ScanFeedback row =
        (getIt<ScanFeedbackRepository>() as FakeScanFeedbackRepository)
            .rows
            .values
            .single;
    expect(row.outcome, 'none');
    expect(row.items, 0);

    await disposeTree(tester);
  });
}
