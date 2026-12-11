import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart' show CategoryKind;
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/core/util/undo_snackbar.dart';
import 'package:oboje_app/features/finance/domain/finance_failure.dart';
import 'package:oboje_app/features/finance/domain/usecases/add_category_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/delete_category_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/rename_category_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/set_category_budget_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/categories_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/categories_state.dart';

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchMonth extends Mock implements WatchMonthTransactionsUseCase {}

class _MockAddCategory extends Mock implements AddCategoryUseCase {}

class _MockRenameCategory extends Mock implements RenameCategoryUseCase {}

class _MockDeleteCategory extends Mock implements DeleteCategoryUseCase {}

class _MockSetBudget extends Mock implements SetCategoryBudgetUseCase {}

const Category _groceries = Category(
  id: 'c1',
  name: 'Groceries',
  icon: 'piggy-bank',
  color: '#7A6F68',
  kind: CategoryKind.expense,
);

void main() {
  setUpAll(() {
    registerFallbackValue(CategoryKind.expense);
    registerFallbackValue(DateTime(2026));
  });

  late _MockWatchCategories watchCategories;
  late _MockWatchMonth watchMonth;
  late _MockAddCategory addCategory;
  late _MockRenameCategory renameCategory;
  late _MockDeleteCategory deleteCategory;
  late _MockSetBudget setBudget;
  late StreamController<List<Category>> categoriesController;
  late StreamController<List<Transaction>> monthController;

  CategoriesCubit buildCubit() => CategoriesCubit(
    watchCategories,
    watchMonth,
    addCategory,
    renameCategory,
    deleteCategory,
    setBudget,
    FixedClock(DateTime(2026, 3, 15)),
  );

  setUp(() {
    watchCategories = _MockWatchCategories();
    watchMonth = _MockWatchMonth();
    addCategory = _MockAddCategory();
    renameCategory = _MockRenameCategory();
    deleteCategory = _MockDeleteCategory();
    setBudget = _MockSetBudget();
    when(() => setBudget(any(), any())).thenAnswer((_) async {});
    categoriesController = StreamController<List<Category>>.broadcast();
    monthController = StreamController<List<Transaction>>.broadcast();
    when(() => watchCategories())
        .thenAnswer((_) => categoriesController.stream);
    when(() => watchMonth(any())).thenAnswer((_) => monthController.stream);
  });

  tearDown(() async {
    await categoriesController.close();
    await monthController.close();
  });

  blocTest<CategoriesCubit, CategoriesState>(
    'start emits loaded once the stream delivers',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      categoriesController.add([_groceries]);
      monthController.add(const <Transaction>[]);
    },
    expect: () => [
      const CategoriesState.loaded([_groceries]),
    ],
  );

  blocTest<CategoriesCubit, CategoriesState>(
    'renameCategory delegates to the use case',
    build: buildCubit,
    setUp: () =>
        when(() => renameCategory('c1', 'Food')).thenAnswer((_) async {}),
    act: (cubit) => cubit.renameCategory('c1', 'Food'),
    verify: (_) => verify(() => renameCategory('c1', 'Food')).called(1),
  );

  blocTest<CategoriesCubit, CategoriesState>(
    'addCategory delegates to the use case',
    build: buildCubit,
    setUp: () => when(
      () => addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#000000',
        kind: CategoryKind.expense,
      ),
    ).thenAnswer((_) async => _groceries),
    act: (cubit) => cubit.addCategory(
      name: 'Rent',
      icon: 'home',
      color: '#000000',
      kind: CategoryKind.expense,
    ),
    verify: (_) => verify(
      () => addCategory(
        name: 'Rent',
        icon: 'home',
        color: '#000000',
        kind: CategoryKind.expense,
      ),
    ).called(1),
  );

  group('deleteCategory', () {
    test('returns true when the use case succeeds', () async {
      when(() => deleteCategory('c1')).thenAnswer((_) async {});
      final cubit = buildCubit();

      expect(await cubit.deleteCategory(_groceries), isTrue);

      await cubit.close();
    });

    test('returns false on FinanceFailure(category_in_use) instead of '
        'letting it propagate', () async {
      when(
        () => deleteCategory('c1'),
      ).thenAnswer((_) async => throw const FinanceFailure('category_in_use'));
      final cubit = buildCubit();

      expect(await cubit.deleteCategory(_groceries), isFalse);

      await cubit.close();
    });
  });

  group('undo', () {
    setUp(() {
      CategoriesCubit.undoDelay = const Duration(milliseconds: 20);
    });

    tearDown(() {
      CategoriesCubit.undoDelay = kUndoDelay;
    });

    test(
      'undoDelete re-creates the just-deleted category via addCategory',
      () async {
        when(() => deleteCategory('c1')).thenAnswer((_) async {});
        when(
          () => addCategory(
            name: 'Groceries',
            icon: 'piggy-bank',
            color: '#7A6F68',
            kind: CategoryKind.expense,
          ),
        ).thenAnswer((_) async => _groceries);
        final cubit = buildCubit();

        expect(await cubit.deleteCategory(_groceries), isTrue);
        await cubit.undoDelete();

        verify(
          () => addCategory(
            name: 'Groceries',
            icon: 'piggy-bank',
            color: '#7A6F68',
            kind: CategoryKind.expense,
          ),
        ).called(1);

        await cubit.close();
      },
    );

    test(
      'undoDelete restores the monthly budget on the new category',
      () async {
        const Category budgeted = Category(
          id: 'c1',
          name: 'Groceries',
          icon: 'piggy-bank',
          color: '#7A6F68',
          kind: CategoryKind.expense,
          monthlyBudgetMinor: 25000,
        );
        when(() => deleteCategory('c1')).thenAnswer((_) async {});
        when(
          () => addCategory(
            name: 'Groceries',
            icon: 'piggy-bank',
            color: '#7A6F68',
            kind: CategoryKind.expense,
          ),
        ).thenAnswer((_) async => budgeted.copyWith(id: 'c2'));
        final cubit = buildCubit();

        expect(await cubit.deleteCategory(budgeted), isTrue);
        await cubit.undoDelete();

        verify(() => setBudget('c2', 25000)).called(1);
        await cubit.close();
      },
    );

    test('undoDelete sets no budget for a category that had none', () async {
      when(() => deleteCategory('c1')).thenAnswer((_) async {});
      when(
        () => addCategory(
          name: any(named: 'name'),
          icon: any(named: 'icon'),
          color: any(named: 'color'),
          kind: any(named: 'kind'),
        ),
      ).thenAnswer((_) async => _groceries.copyWith(id: 'c2'));
      final cubit = buildCubit();

      expect(await cubit.deleteCategory(_groceries), isTrue);
      await cubit.undoDelete();

      verifyNever(() => setBudget(any(), any()));
      await cubit.close();
    });

    test('undoDelete is a no-op once undoDelay has elapsed', () async {
      when(() => deleteCategory('c1')).thenAnswer((_) async {});
      final cubit = buildCubit();

      expect(await cubit.deleteCategory(_groceries), isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      await cubit.undoDelete();

      verifyNever(
        () => addCategory(
          name: any(named: 'name'),
          icon: any(named: 'icon'),
          color: any(named: 'color'),
          kind: any(named: 'kind'),
        ),
      );

      await cubit.close();
    });

    test(
      'undoDelete does nothing after a refused (category_in_use) delete',
      () async {
        when(() => deleteCategory('c1')).thenAnswer(
          (_) async => throw const FinanceFailure('category_in_use'),
        );
        final cubit = buildCubit();

        expect(await cubit.deleteCategory(_groceries), isFalse);
        await cubit.undoDelete();

        verifyNever(
          () => addCategory(
            name: any(named: 'name'),
            icon: any(named: 'icon'),
            color: any(named: 'color'),
            kind: any(named: 'kind'),
          ),
        );

        await cubit.close();
      },
    );
  });
}
