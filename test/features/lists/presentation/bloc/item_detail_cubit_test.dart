import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/attachments/domain/entities/attachment.dart';
import 'package:twogether_app/features/attachments/domain/repositories/attachments_repository.dart';
import 'package:twogether_app/features/lists/domain/entities/list_item.dart';
import 'package:twogether_app/features/lists/domain/usecases/mark_purchased_use_case.dart';
import 'package:twogether_app/features/lists/domain/usecases/update_item_use_case.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_item_use_case.dart';
import 'package:twogether_app/features/lists/presentation/bloc/item_detail_cubit.dart';
import 'package:twogether_app/features/lists/presentation/bloc/item_detail_state.dart';

class _MockWatchItem extends Mock implements WatchItemUseCase {}

class _MockUpdateItem extends Mock implements UpdateItemUseCase {}

class _MockMarkPurchased extends Mock implements MarkPurchasedUseCase {}

class _MockAttachmentsRepository extends Mock
    implements AttachmentsRepository {}

const Attachment _attachment = Attachment(
  id: 'a1',
  parentType: AttachmentParent.listItem,
  parentId: 'i1',
  width: 10,
  height: 10,
  position: 0,
);

ListItem _item({
  String id = 'i1',
  String text = 'Tiles',
  bool isChecked = false,
  bool isPurchased = false,
  int? estimatedCost,
}) {
  return ListItem(
    id: id,
    listId: 'l1',
    text: text,
    isChecked: isChecked,
    position: 0,
    createdBy: 'u1',
    updatedAt: DateTime.utc(2026, 1, 1),
    isPurchased: isPurchased,
    estimatedCost: estimatedCost,
  );
}

void main() {
  late _MockWatchItem watchItem;
  late _MockUpdateItem updateItem;
  late _MockMarkPurchased markPurchased;
  late _MockAttachmentsRepository attachments;
  late AppDatabase db;
  late CurrentPartnership current;
  late StreamController<ListItem?> itemController;
  late StreamController<List<Attachment>> attachmentsController;

  ItemDetailCubit buildCubit() => ItemDetailCubit(
    'i1',
    watchItem,
    updateItem,
    markPurchased,
    attachments,
    db,
    current,
  );

  setUp(() {
    watchItem = _MockWatchItem();
    updateItem = _MockUpdateItem();
    markPurchased = _MockMarkPurchased();
    attachments = _MockAttachmentsRepository();
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
      );
    itemController = StreamController<ListItem?>.broadcast();
    attachmentsController = StreamController<List<Attachment>>.broadcast();
    when(() => watchItem('i1')).thenAnswer((_) => itemController.stream);
    when(() => attachments.watchForItem('i1'))
        .thenAnswer((_) => attachmentsController.stream);
    when(
      () => updateItem(
        any(),
        text: any(named: 'text'),
        description: any(named: 'description'),
        url: any(named: 'url'),
        dueDate: any(named: 'dueDate'),
        clearDueDate: any(named: 'clearDueDate'),
        estimatedCost: any(named: 'estimatedCost'),
        clearEstimatedCost: any(named: 'clearEstimatedCost'),
        assignedTo: any(named: 'assignedTo'),
        clearAssignee: any(named: 'clearAssignee'),
      ),
    ).thenAnswer((_) async {});
    when(() => markPurchased(any(), purchased: any(named: 'purchased')))
        .thenAnswer((_) async {});
    ItemDetailCubit.saveDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    ItemDetailCubit.saveDelay = const Duration(milliseconds: 500);
    await itemController.close();
    await attachmentsController.close();
    await db.close();
  });

  group('ItemDetailCubit', () {
    blocTest<ItemDetailCubit, ItemDetailState>(
      'start emits loaded once both the item and attachments streams '
      'deliver',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        itemController.add(_item());
        attachmentsController.add(const <Attachment>[]);
      },
      expect: () => [ItemDetailState.loaded(_item(), const <Attachment>[])],
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'start emits missing when the item stream delivers null',
      build: buildCubit,
      act: (cubit) {
        cubit.start();
        attachmentsController.add(const <Attachment>[]);
        itemController.add(null);
      },
      expect: () => const [ItemDetailState.missing()],
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'saveText debounces and only sends the last value once saveDelay '
      'elapses',
      build: buildCubit,
      act: (cubit) async {
        cubit.saveText('Til');
        cubit.saveText('Tile');
        cubit.saveText('Tiles!');
        await Future<void>.delayed(const Duration(milliseconds: 40));
      },
      verify: (_) {
        verify(() => updateItem('i1', text: 'Tiles!')).called(1);
        verifyNever(() => updateItem('i1', text: 'Til'));
        verifyNever(() => updateItem('i1', text: 'Tile'));
      },
    );

    test('close() flushes a still-pending debounced save instead of '
        'dropping it', () async {
      ItemDetailCubit.saveDelay = const Duration(seconds: 30);
      final cubit = buildCubit();
      cubit.saveDescription('matte white');

      await cubit.close();

      verify(() => updateItem('i1', description: 'matte white')).called(1);
    });

    blocTest<ItemDetailCubit, ItemDetailState>(
      'setDueDate with a date delegates with dueDate set',
      build: buildCubit,
      act: (cubit) => cubit.setDueDate(DateTime.utc(2026, 9, 20)),
      verify: (_) {
        verify(() => updateItem('i1', dueDate: DateTime.utc(2026, 9, 20)))
            .called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'setDueDate(null) delegates with clearDueDate: true',
      build: buildCubit,
      act: (cubit) => cubit.setDueDate(null),
      verify: (_) {
        verify(() => updateItem('i1', clearDueDate: true)).called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'setCost(null) delegates with clearEstimatedCost: true',
      build: buildCubit,
      act: (cubit) => cubit.setCost(null),
      verify: (_) {
        verify(() => updateItem('i1', clearEstimatedCost: true)).called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'setAssignee(null) delegates with clearAssignee: true',
      build: buildCubit,
      act: (cubit) => cubit.setAssignee(null),
      verify: (_) {
        verify(() => updateItem('i1', clearAssignee: true)).called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'togglePurchased calls MarkPurchasedUseCase with the inverse of the '
      'current value',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        itemController.add(_item(isPurchased: false));
        attachmentsController.add(const <Attachment>[]);
        await Future<void>.delayed(Duration.zero);
        await cubit.togglePurchased();
      },
      verify: (_) {
        verify(() => markPurchased('i1', purchased: true)).called(1);
      },
    );

    test('togglePurchased emits purchasedWithCost only when the item has an '
        'estimated cost', () async {
      final cubit = buildCubit();
      final List<ItemDetailEffect> effects = [];
      final sub = cubit.effects.listen(effects.add);

      cubit.start();
      itemController.add(_item(estimatedCost: null));
      attachmentsController.add(const <Attachment>[]);
      await Future<void>.delayed(Duration.zero);
      await cubit.togglePurchased();

      expect(effects, isEmpty);
      await sub.cancel();
      await cubit.close();
    });

    test('togglePurchased emits purchasedWithCost when the item has an '
        'estimated cost and is being marked purchased', () async {
      final cubit = buildCubit();
      final List<ItemDetailEffect> effects = [];
      final sub = cubit.effects.listen(effects.add);

      cubit.start();
      itemController.add(_item(estimatedCost: 32000));
      attachmentsController.add(const <Attachment>[]);
      await Future<void>.delayed(Duration.zero);
      await cubit.togglePurchased();
      await Future<void>.delayed(Duration.zero);

      expect(effects, [ItemDetailEffect.purchasedWithCost]);
      await sub.cancel();
      await cubit.close();
    });

    test('togglePurchased does not emit purchasedWithCost when undoing a '
        'purchase, even with an estimated cost', () async {
      final cubit = buildCubit();
      final List<ItemDetailEffect> effects = [];
      final sub = cubit.effects.listen(effects.add);

      cubit.start();
      itemController.add(_item(estimatedCost: 32000, isPurchased: true));
      attachmentsController.add(const <Attachment>[]);
      await Future<void>.delayed(Duration.zero);
      await cubit.togglePurchased();
      await Future<void>.delayed(Duration.zero);

      expect(effects, isEmpty);
      verify(() => markPurchased('i1', purchased: false)).called(1);
      await sub.cancel();
      await cubit.close();
    });

    blocTest<ItemDetailCubit, ItemDetailState>(
      'addPhoto(fromCamera: true) delegates to AttachmentsRepository',
      build: buildCubit,
      setUp: () {
        when(() => attachments.addFromPicker('i1', fromCamera: true))
            .thenAnswer((_) async => null);
      },
      act: (cubit) => cubit.addPhoto(fromCamera: true),
      verify: (_) {
        verify(() => attachments.addFromPicker('i1', fromCamera: true))
            .called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'removePhoto delegates to AttachmentsRepository',
      build: buildCubit,
      setUp: () {
        when(() => attachments.remove('a1')).thenAnswer((_) async {});
      },
      act: (cubit) => cubit.removePhoto('a1'),
      verify: (_) {
        verify(() => attachments.remove('a1')).called(1);
      },
    );

    blocTest<ItemDetailCubit, ItemDetailState>(
      'fileFor delegates to AttachmentsRepository',
      build: buildCubit,
      setUp: () {
        when(() => attachments.fileFor(_attachment))
            .thenAnswer((_) async => null);
      },
      act: (cubit) => cubit.fileFor(_attachment),
      verify: (_) {
        verify(() => attachments.fileFor(_attachment)).called(1);
      },
    );
  });
}
