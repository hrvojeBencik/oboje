import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/attachments/domain/entities/attachment.dart';
import 'package:oboje_app/features/attachments/domain/repositories/attachments_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/receipts/domain/entities/receipt_entry.dart';
import 'package:oboje_app/features/receipts/domain/repositories/receipts_repository.dart';
import 'package:oboje_app/features/receipts/presentation/bloc/receipts_cubit.dart';
import 'package:oboje_app/features/receipts/presentation/bloc/receipts_state.dart';

class _MockReceiptsRepository extends Mock implements ReceiptsRepository {}

class _MockAttachmentsRepository extends Mock
    implements AttachmentsRepository {}

void main() {
  late _MockReceiptsRepository receiptsRepo;
  late _MockAttachmentsRepository attachmentsRepo;
  late StreamController<List<ReceiptEntry>> photosController;
  late StreamController<List<WarrantyEntry>> warrantiesController;
  late List<AnalyticsRecord> events;
  late ReceiptsCubit cubit;

  final DateTime now = DateTime(2026, 12, 11);
  const Category tech = Category(
    id: 'c-tech',
    name: 'Electronics',
    icon: 'devices',
    color: '#4463FF',
    kind: CategoryKind.expense,
  );
  const Category dining = Category(
    id: 'c-dining',
    name: 'Dining',
    icon: 'restaurant',
    color: '#FF8A3D',
    kind: CategoryKind.expense,
  );

  ReceiptEntry photo(
    String id, {
    required DateTime date,
    required Category category,
    String? note,
  }) => ReceiptEntry(
    attachment: Attachment(
      id: 'att-$id',
      parentType: AttachmentParent.transaction,
      parentId: id,
      localPath: '/tmp/$id.jpg',
      width: 100,
      height: 100,
      position: 0,
    ),
    transaction: Transaction(
      id: id,
      amount: 4200,
      type: TransactionType.expense,
      categoryId: category.id,
      paidBy: Payer.user1,
      occurredOn: date,
      note: note,
      createdBy: 'u1',
      updatedAt: date,
    ),
    category: category,
  );

  setUpAll(() {
    registerFallbackValue(
      const Attachment(
        id: 'fallback',
        parentType: AttachmentParent.transaction,
        parentId: 'tx',
        width: 1,
        height: 1,
        position: 0,
      ),
    );
  });

  setUp(() {
    receiptsRepo = _MockReceiptsRepository();
    attachmentsRepo = _MockAttachmentsRepository();
    photosController = StreamController<List<ReceiptEntry>>.broadcast();
    warrantiesController = StreamController<List<WarrantyEntry>>.broadcast();
    when(() => receiptsRepo.watchReceiptPhotos())
        .thenAnswer((_) => photosController.stream);
    when(() => receiptsRepo.watchWarranties())
        .thenAnswer((_) => warrantiesController.stream);
    events = <AnalyticsRecord>[];
    Analytics.debugRecorder = events.add;
    cubit = ReceiptsCubit(receiptsRepo, attachmentsRepo, FixedClock(now));
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await cubit.close();
    await photosController.close();
    await warrantiesController.close();
  });

  test(
    'tracks receipts.opened and applies category, month and search filters',
    () async {
      cubit.start(source: 'overview');
      expect(
        events
            .singleWhere((e) => e.type == AnalyticsEvent.receiptsOpened)
            .props,
        <String, Object?>{'source': 'overview'},
      );

      final List<ReceiptEntry> sample = <ReceiptEntry>[
        photo(
          't1',
          date: DateTime(2026, 12, 10),
          category: tech,
          note: 'Laptop',
        ),
        photo(
          't2',
          date: DateTime(2026, 12, 3),
          category: dining,
          note: 'Sushi',
        ),
        photo(
          't3',
          date: DateTime(2026, 11, 15),
          category: tech,
          note: 'Cable',
        ),
      ];
      photosController.add(sample);
      warrantiesController.add(const <WarrantyEntry>[]);
      await pumpEventQueue();

      final ReceiptsLoaded loaded = cubit.state as ReceiptsLoaded;
      expect(loaded.groups, hasLength(2));
      expect(loaded.categories.map((c) => c.id), ['c-dining', 'c-tech']);
      expect(loaded.months, [DateTime(2026, 12), DateTime(2026, 11)]);

      // Filter by category
      cubit.setCategoryFilter('c-tech');
      expect(
        (cubit.state as ReceiptsLoaded).groups
            .expand((g) => g.entries)
            .map((e) => e.transaction.id),
        ['t1', 't3'],
      );
      expect(
        events.last,
        isA<AnalyticsRecord>()
            .having((r) => r.type, 'type', AnalyticsEvent.receiptsFiltered)
            .having((r) => r.props, 'props', {'by': 'category'}),
      );

      // Filter by month
      cubit.setMonthFilter(DateTime(2026, 11, 20));
      expect(
        (cubit.state as ReceiptsLoaded).groups
            .expand((g) => g.entries)
            .map((e) => e.transaction.id),
        ['t3'],
      );
      expect(
        events.last,
        isA<AnalyticsRecord>()
            .having((r) => r.type, 'type', AnalyticsEvent.receiptsFiltered)
            .having((r) => r.props, 'props', {'by': 'month'}),
      );

      // Clear filters then search: receipts.searched fires only once per visit
      cubit.clearFilters();
      cubit.setQuery('sush');
      expect(
        (cubit.state as ReceiptsLoaded).groups
            .expand((g) => g.entries)
            .map((e) => e.transaction.id),
        ['t2'],
      );
      cubit.setQuery('sushi');
      cubit.setQuery('dining');
      expect(
        events.where((e) => e.type == AnalyticsEvent.receiptsSearched),
        hasLength(1),
      );
    },
  );

  test(
    'memoises fileFor futures per attachment across repeated calls',
    () async {
      final ReceiptEntry item = photo(
        't1',
        date: DateTime(2026, 12, 10),
        category: tech,
        note: 'Laptop',
      );
      final File fakeFile = File('/tmp/t1.jpg');
      when(() => attachmentsRepo.fileFor(item.attachment))
          .thenAnswer((_) async => fakeFile);

      final Future<File?> f1 = cubit.fileFor(item.attachment);
      final Future<File?> f2 = cubit.fileFor(item.attachment);
      expect(identical(f1, f2), isTrue);
      expect(await f1, fakeFile);
      verify(() => attachmentsRepo.fileFor(item.attachment)).called(1);
    },
  );

  test('a failed download resolves to null and is retried next time', () async {
    final ReceiptEntry item = photo(
      't1',
      date: DateTime(2026, 12, 10),
      category: tech,
    );
    int calls = 0;
    final File fakeFile = File('/tmp/t1.jpg');
    when(() => attachmentsRepo.fileFor(item.attachment)).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const SocketException('offline');
      return fakeFile;
    });

    expect(await cubit.fileFor(item.attachment), isNull);
    expect(await cubit.fileFor(item.attachment), fakeFile);
    expect(calls, 2);
  });

  test('deleting the last photo clears active filters', () async {
    cubit.start(source: 'money');
    photosController.add(<ReceiptEntry>[
      photo('t1', date: DateTime(2026, 12, 10), category: tech, note: 'Laptop'),
    ]);
    warrantiesController.add(const <WarrantyEntry>[]);
    await pumpEventQueue();
    cubit.setCategoryFilter('c-tech');
    cubit.setMonthFilter(DateTime(2026, 12));
    expect((cubit.state as ReceiptsLoaded).hasActiveFilters, isTrue);

    photosController.add(const <ReceiptEntry>[]);
    await pumpEventQueue();

    final ReceiptsLoaded loaded = cubit.state as ReceiptsLoaded;
    expect(loaded.hasActiveFilters, isFalse);
    expect(loaded.selectedCategoryId, isNull);
    expect(loaded.selectedMonth, isNull);
  });

  test('a selected category that no longer exists is dropped', () async {
    cubit.start(source: 'money');
    photosController.add(<ReceiptEntry>[
      photo('t1', date: DateTime(2026, 12, 10), category: tech),
      photo('t2', date: DateTime(2026, 12, 9), category: dining),
    ]);
    warrantiesController.add(const <WarrantyEntry>[]);
    await pumpEventQueue();
    cubit.setCategoryFilter('c-tech');

    photosController.add(<ReceiptEntry>[
      photo('t2', date: DateTime(2026, 12, 9), category: dining),
    ]);
    await pumpEventQueue();

    final ReceiptsLoaded loaded = cubit.state as ReceiptsLoaded;
    expect(loaded.selectedCategoryId, isNull);
    expect(loaded.groups.expand((g) => g.entries), hasLength(1));
  });
}
