import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/finance/data/recurring_materializer.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/fund.dart';
import 'package:twogether_app/features/finance/domain/entities/recurring_rule.dart';
import 'package:twogether_app/features/finance/domain/usecases/delete_rule_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/set_rule_active_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_funds_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_rules_use_case.dart';
import 'package:twogether_app/features/finance/presentation/bloc/recurring_cubit.dart';
import 'package:twogether_app/features/finance/presentation/bloc/recurring_state.dart';

class _MockWatchRules extends Mock implements WatchRulesUseCase {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchFunds extends Mock implements WatchFundsUseCase {}

class _MockSetRuleActive extends Mock implements SetRuleActiveUseCase {}

class _MockDeleteRule extends Mock implements DeleteRuleUseCase {}

class _MockRecurringMaterializer extends Mock
    implements RecurringMaterializer {}

RecurringRule _rule(String id, {bool isActive = true}) => RecurringRule(
  id: id,
  amount: 1200,
  type: TransactionType.expense,
  categoryId: 'c1',
  paidBy: Payer.user1,
  frequency: Frequency.monthly,
  nextRunOn: DateTime.utc(2026, 10, 1),
  isActive: isActive,
);

void main() {
  late _MockWatchRules watchRules;
  late _MockWatchCategories watchCategories;
  late _MockWatchFunds watchFunds;
  late _MockSetRuleActive setRuleActive;
  late _MockDeleteRule deleteRule;
  late _MockRecurringMaterializer materializer;
  late AppDatabase db;
  late CurrentPartnership current;
  late StreamController<List<RecurringRule>> rulesController;
  late StreamController<List<Category>> categoriesController;
  late StreamController<List<Fund>> fundsController;

  RecurringCubit buildCubit() => RecurringCubit(
    watchRules,
    watchCategories,
    watchFunds,
    setRuleActive,
    deleteRule,
    current,
    db,
    materializer,
  );

  setUp(() {
    watchRules = _MockWatchRules();
    watchCategories = _MockWatchCategories();
    watchFunds = _MockWatchFunds();
    setRuleActive = _MockSetRuleActive();
    deleteRule = _MockDeleteRule();
    materializer = _MockRecurringMaterializer();
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    rulesController = StreamController<List<RecurringRule>>.broadcast();
    categoriesController = StreamController<List<Category>>.broadcast();
    fundsController = StreamController<List<Fund>>.broadcast();

    when(() => watchRules()).thenAnswer((_) => rulesController.stream);
    when(() => watchCategories())
        .thenAnswer((_) => categoriesController.stream);
    when(() => watchFunds()).thenAnswer((_) => fundsController.stream);
    when(() => setRuleActive(any(), any())).thenAnswer((_) async {});
    when(() => deleteRule(any())).thenAnswer((_) async {});
    when(() => materializer.run()).thenAnswer((_) async => 0);
    RecurringCubit.undoDelay = const Duration(milliseconds: 20);
  });

  tearDown(() async {
    RecurringCubit.undoDelay = const Duration(seconds: 8);
    await rulesController.close();
    await categoriesController.close();
    await fundsController.close();
    await db.close();
  });

  void emitAll({
    List<RecurringRule> rules = const [],
    List<Category> categories = const [],
    List<Fund> funds = const [],
  }) {
    rulesController.add(rules);
    categoriesController.add(categories);
    fundsController.add(funds);
  }

  blocTest<RecurringCubit, RecurringState>(
    'start emits loaded with the rules/categories/funds once every '
    'stream delivers',
    build: buildCubit,
    act: (cubit) {
      cubit.start();
      emitAll(rules: [_rule('r1')]);
    },
    verify: (cubit) {
      final state = cubit.state as RecurringLoaded;
      expect(state.rules, [_rule('r1')]);
    },
  );

  blocTest<RecurringCubit, RecurringState>(
    'setRuleActive delegates to the use case',
    build: buildCubit,
    act: (cubit) => cubit.setRuleActive('r1', false),
    verify: (_) => verify(() => setRuleActive('r1', false)).called(1),
  );

  blocTest<RecurringCubit, RecurringState>(
    'setRuleActive(true) runs the materializer so a rule due today '
    'creates its transaction immediately instead of waiting for relaunch',
    build: buildCubit,
    act: (cubit) => cubit.setRuleActive('r1', true),
    verify: (_) => verify(() => materializer.run()).called(1),
  );

  blocTest<RecurringCubit, RecurringState>(
    'setRuleActive(false) does not run the materializer',
    build: buildCubit,
    act: (cubit) => cubit.setRuleActive('r1', false),
    verify: (_) => verifyNever(() => materializer.run()),
  );

  group('delete with undo', () {
    blocTest<RecurringCubit, RecurringState>(
      'deleteRule hides it immediately and commits after undoDelay',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        emitAll(rules: [_rule('r1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteRule('r1');
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (cubit) {
        final state = cubit.state as RecurringLoaded;
        expect(state.rules, isEmpty);
        verify(() => deleteRule('r1')).called(1);
      },
    );

    blocTest<RecurringCubit, RecurringState>(
      'undoDelete cancels the pending delete and restores the rule',
      build: buildCubit,
      act: (cubit) async {
        cubit.start();
        emitAll(rules: [_rule('r1')]);
        await Future<void>.delayed(Duration.zero);
        cubit.deleteRule('r1');
        cubit.undoDelete();
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (cubit) {
        final state = cubit.state as RecurringLoaded;
        expect(state.rules, hasLength(1));
        verifyNever(() => deleteRule('r1'));
      },
    );
  });
}
