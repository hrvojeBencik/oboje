import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/session/last_used_list.dart';
import 'package:oboje_app/core/testing/fake_text_recognizer.dart';
import 'package:oboje_app/features/lists/domain/entities/list_item.dart';
import 'package:oboje_app/features/lists/domain/usecases/add_item_use_case.dart';
import 'package:oboje_app/features/scan/domain/recognized_line.dart';
import 'package:oboje_app/features/scan/domain/text_recognizer.dart';
import 'package:oboje_app/features/scan/presentation/bloc/scan_list_cubit.dart';
import 'package:oboje_app/features/scan/presentation/bloc/scan_list_state.dart';

class _MockAddItemUseCase extends Mock implements AddItemUseCase {}

class _MockLastUsedList extends Mock implements LastUsedList {}

ListItem _fakeItem(String listId, String text, int position) => ListItem(
  id: 'item-$position',
  listId: listId,
  text: text,
  position: position,
  isChecked: false,
  createdBy: 'u1',
  updatedAt: DateTime(2026, 12, 10),
);

Future<XFile> _createTempPhoto() async {
  final Directory dir = await Directory.systemTemp.createTemp(
    'scan_list_cubit_test_',
  );
  final File file = File('${dir.path}/list.jpg');
  await file.writeAsBytes(<int>[1, 2, 3, 4]);
  return XFile(file.path);
}

void main() {
  late FakeTextRecognizer recognizer;
  late _MockAddItemUseCase addItem;
  late _MockLastUsedList lastUsedList;

  setUp(() {
    recognizer = FakeTextRecognizer();
    addItem = _MockAddItemUseCase();
    lastUsedList = _MockLastUsedList();
    int counter = 0;
    when(() => addItem(any(), any())).thenAnswer((Invocation inv) async {
      final String listId = inv.positionalArguments[0] as String;
      final String text = inv.positionalArguments[1] as String;
      return _fakeItem(listId, text, counter++);
    });
  });

  ScanListCubit buildCubit({
    String listId = 'list-1',
    String? listName = 'Groceries',
  }) => ScanListCubit(listId, listName, recognizer, addItem, lastUsedList);

  test('scanFile parses lines, drops list heading, selects all items and deletes temp file', () async {
    recognizer.lines = const <RecognizedLine>[
      RecognizedLine('Groceries'),
      RecognizedLine('1. Milk'),
      RecognizedLine('2. 2 kg flour'),
      RecognizedLine('- Eggs'),
    ];
    final XFile photo = await _createTempPhoto();
    expect(File(photo.path).existsSync(), isTrue);

    final ScanListCubit cubit = buildCubit();
    addTearDown(cubit.close);

    await cubit.scanFile(photo);

    expect(File(photo.path).existsSync(), isFalse);
    final ScanListReview review = cubit.state as ScanListReview;
    expect(review.items.map((ScannedListItem i) => i.text), <String>[
      'Milk',
      '2 kg flour',
      'Eggs',
    ]);
    expect(review.items.every((ScannedListItem i) => i.selected), isTrue);
    expect(review.selectedCount, 3);
  });

  test(
    'scanFile reads in the list mode, keeps the best pass and repairs words',
    () async {
      RecognizedLine at(String text, double top, int pass) => RecognizedLine(
        text,
        left: 0.1,
        top: top,
        width: 0.4,
        height: 0.05,
        pass: pass,
      );
      recognizer.lines = const <RecognizedLine>[RecognizedLine('wrong mode')];
      recognizer.listLines = <RecognizedLine>[
        at('melee', 0.1, 0),
        at('help', 0.2, 0),
        at('2 kg brash', 0.3, 0),
        at('mleko', 0.1, 1),
        at('hleb', 0.2, 1),
        at('2 kg brasna', 0.3, 1),
      ];
      final XFile photo = await _createTempPhoto();
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.scanFile(photo);

      final ScanListReview review = cubit.state as ScanListReview;
      expect(review.items.map((ScannedListItem i) => i.text), <String>[
        'mleko',
        'hleb',
        '2 kg brašna',
      ]);
    },
  );

  test(
    'scanFile emits empty and deletes temp file when no items found',
    () async {
      recognizer.lines = const <RecognizedLine>[
        RecognizedLine('---'),
        RecognizedLine('a'),
      ];
      final XFile photo = await _createTempPhoto();
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.scanFile(photo);

      expect(File(photo.path).existsSync(), isFalse);
      expect(cubit.state, const ScanListState.empty());
    },
  );

  test(
    'scanFile emits empty and still deletes temp file when recognizer throws',
    () async {
      recognizer.failNext();
      final XFile photo = await _createTempPhoto();
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.scanFile(photo);

      expect(File(photo.path).existsSync(), isFalse);
      expect(cubit.state, const ScanListState.empty());
    },
  );

  test(
    'toggleItem and editItem update selectedCount and selectedTexts',
    () async {
      recognizer.lines = const <RecognizedLine>[
        RecognizedLine('Milk'),
        RecognizedLine('Bread'),
        RecognizedLine('Butter'),
      ];
      final XFile photo = await _createTempPhoto();
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.scanFile(photo);

      cubit.toggleItem(1);
      ScanListReview review = cubit.state as ScanListReview;
      expect(review.selectedCount, 2);
      expect(review.selectedTexts, <String>['Milk', 'Butter']);

      cubit.editItem(0, '  Oat milk  ');
      cubit.editItem(2, '   ');
      review = cubit.state as ScanListReview;
      expect(review.selectedCount, 1);
      expect(review.selectedTexts, <String>['Oat milk']);

      cubit.toggleItem(1);
      review = cubit.state as ScanListReview;
      expect(review.selectedCount, 2);
      expect(review.selectedTexts, <String>['Oat milk', 'Bread']);
    },
  );

  test('addSelected adds checked non-empty items in order and updates lastUsedList', () async {
    recognizer.lines = const <RecognizedLine>[
      RecognizedLine('Milk'),
      RecognizedLine('Bread'),
      RecognizedLine('Eggs'),
    ];
    final XFile photo = await _createTempPhoto();
    final ScanListCubit cubit = buildCubit(listId: 'list-42');
    addTearDown(cubit.close);
    await cubit.scanFile(photo);

    cubit.toggleItem(1); // untick Bread
    cubit.editItem(0, 'Whole milk');

    final List<String> addedOrder = <String>[];
    when(() => addItem('list-42', any())).thenAnswer((Invocation inv) async {
      final String text = inv.positionalArguments[1] as String;
      addedOrder.add(text);
      return _fakeItem('list-42', text, addedOrder.length);
    });

    await cubit.addSelected();

    expect(addedOrder, <String>['Whole milk', 'Eggs']);
    verify(() => lastUsedList.set('list-42')).called(1);
    expect(cubit.state, const ScanListState.added(count: 2));
  });

  test('addSelected does nothing when nothing is selected', () async {
    recognizer.lines = const <RecognizedLine>[RecognizedLine('Milk')];
    final XFile photo = await _createTempPhoto();
    final ScanListCubit cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.scanFile(photo);

    cubit.toggleItem(0);
    await cubit.addSelected();

    verifyNever(() => addItem(any(), any()));
    expect(cubit.state, isA<ScanListReview>());
  });

  test('addSelected failure preserves edits and sets addFailed', () async {
    recognizer.lines = const <RecognizedLine>[RecognizedLine('Milk')];
    final XFile photo = await _createTempPhoto();
    final ScanListCubit cubit = buildCubit();
    addTearDown(cubit.close);
    await cubit.scanFile(photo);

    cubit.editItem(0, 'Almond milk');
    when(() => addItem(any(), any())).thenThrow(StateError('db error'));

    await cubit.addSelected();

    final ScanListReview failed = cubit.state as ScanListReview;
    expect(failed.adding, isFalse);
    expect(failed.addFailed, isTrue);
    expect(failed.items.single.text, 'Almond milk');

    cubit.clearError();
    expect((cubit.state as ScanListReview).addFailed, isFalse);
  });

  test(
    'concurrent scanFile is ignored and still deletes its temp file',
    () async {
      final completer = Completer<List<RecognizedLine>>();
      final paused = _PausedListRecognizer(completer);
      final ScanListCubit cubit = ScanListCubit(
        'list-1',
        'Groceries',
        paused,
        addItem,
        lastUsedList,
      );
      addTearDown(cubit.close);

      final XFile first = await _createTempPhoto();
      final XFile second = await _createTempPhoto();

      final Future<void> firstScan = cubit.scanFile(first);
      final Future<void> secondScan = cubit.scanFile(second);
      await secondScan;

      expect(paused.calls, 1);
      expect(File(second.path).existsSync(), isFalse);

      completer.complete(const <RecognizedLine>[RecognizedLine('Milk')]);
      await firstScan;

      expect(File(first.path).existsSync(), isFalse);
      expect((cubit.state as ScanListReview).items.single.text, 'Milk');
    },
  );

  group('analytics', () {
    late List<AnalyticsRecord> records;

    setUp(() {
      records = <AnalyticsRecord>[];
      Analytics.debugRecorder = records.add;
    });

    tearDown(() {
      Analytics.debugRecorder = null;
    });

    test('records scan.started, scan.finished with items bucket, and scan.applied unedited', () async {
      recognizer.lines = const <RecognizedLine>[
        RecognizedLine('Milk'),
        RecognizedLine('Bread'),
        RecognizedLine('Eggs'),
      ];
      final XFile photo = await _createTempPhoto();
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.scanFile(photo, fromCamera: true);
      await cubit.addSelected();

      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.scanStarted,
            )
            .props,
        <String, Object?>{'kind': 'list', 'source': 'camera'},
      );
      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
            )
            .props,
        <String, Object?>{'kind': 'list', 'outcome': 'found', 'items': '2-5'},
      );
      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
            )
            .props,
        <String, Object?>{'kind': 'list', 'items': '2-5', 'edited': false},
      );
    });

    test(
      'records scan.applied with edited=true when items are removed or changed',
      () async {
        recognizer.lines = const <RecognizedLine>[
          RecognizedLine('Milk'),
          RecognizedLine('Bread'),
        ];
        final XFile photo = await _createTempPhoto();
        final ScanListCubit cubit = buildCubit();
        addTearDown(cubit.close);

        await cubit.scanFile(photo, fromCamera: false);
        cubit.toggleItem(1);
        await cubit.addSelected();

        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanStarted,
              )
              .props,
          <String, Object?>{'kind': 'list', 'source': 'gallery'},
        );
        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
              )
              .props,
          <String, Object?>{'kind': 'list', 'items': '1', 'edited': true},
        );
      },
    );

    test(
      'records edited=true when item text is changed without removing items',
      () async {
        recognizer.lines = const <RecognizedLine>[RecognizedLine('Milk')];
        final XFile photo = await _createTempPhoto();
        final ScanListCubit cubit = buildCubit();
        addTearDown(cubit.close);

        await cubit.scanFile(photo);
        cubit.editItem(0, 'Oat milk');
        await cubit.addSelected();

        expect(
          records
              .singleWhere(
                (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
              )
              .props,
          <String, Object?>{'kind': 'list', 'items': '1', 'edited': true},
        );
      },
    );

    test('records scan.finished outcome=none and outcome=failed without items prop', () async {
      recognizer.lines = const <RecognizedLine>[RecognizedLine('---')];
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);

      await cubit.scanFile(await _createTempPhoto());
      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
            )
            .props,
        <String, Object?>{'kind': 'list', 'outcome': 'none'},
      );

      records.clear();
      recognizer.failNext();
      await cubit.scanFile(await _createTempPhoto());
      expect(
        records
            .singleWhere(
              (AnalyticsRecord r) => r.type == AnalyticsEvent.scanFinished,
            )
            .props,
        <String, Object?>{'kind': 'list', 'outcome': 'failed'},
      );
    });

    test('itemCountBucket maps 1, 2-5, 6-15, and 16+', () {
      expect(ScanListCubit.itemCountBucket(1), '1');
      expect(ScanListCubit.itemCountBucket(2), '2-5');
      expect(ScanListCubit.itemCountBucket(5), '2-5');
      expect(ScanListCubit.itemCountBucket(6), '6-15');
      expect(ScanListCubit.itemCountBucket(15), '6-15');
      expect(ScanListCubit.itemCountBucket(16), '16+');
    });

    test('does not record scan.applied when addSelected fails', () async {
      recognizer.lines = const <RecognizedLine>[RecognizedLine('Milk')];
      final ScanListCubit cubit = buildCubit();
      addTearDown(cubit.close);
      await cubit.scanFile(await _createTempPhoto());
      when(() => addItem(any(), any())).thenThrow(StateError('db error'));

      await cubit.addSelected();

      expect(
        records.where(
          (AnalyticsRecord r) => r.type == AnalyticsEvent.scanApplied,
        ),
        isEmpty,
      );
    });
  });
}

class _PausedListRecognizer implements TextRecognizer {
  _PausedListRecognizer(this.completer);

  final Completer<List<RecognizedLine>> completer;
  int calls = 0;

  @override
  Future<List<RecognizedLine>> recognize(String imagePath) {
    calls++;
    return completer.future;
  }

  @override
  Future<List<RecognizedLine>> recognizeList(String imagePath) =>
      recognize(imagePath);
}
