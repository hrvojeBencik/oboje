import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/prefs/budget_alert_prefs_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/usecases/set_category_budget_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/edit_category_budget_cubit.dart';

class _MockSetBudget extends Mock implements SetCategoryBudgetUseCase {}

Category _cat({int? budget}) => Category(
  id: 'c1',
  name: 'Groceries',
  icon: 'cart',
  color: '#4A6B5D',
  kind: CategoryKind.expense,
  monthlyBudgetMinor: budget,
);

void main() {
  late _MockSetBudget setBudget;
  late CurrentPartnership current;
  late MemoryBudgetAlertPrefsStore prefs;
  late FakeNotificationGateway gateway;

  setUp(() {
    setBudget = _MockSetBudget();
    when(() => setBudget(any(), any())).thenAnswer((_) async {});
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    prefs = MemoryBudgetAlertPrefsStore();
    gateway = FakeNotificationGateway();
  });

  EditCategoryBudgetCubit build({int? budget, String currency = 'EUR'}) {
    current.set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: currency,
      user1Id: 'u1',
    );
    return EditCategoryBudgetCubit(
      _cat(budget: budget),
      setBudget,
      current,
      prefs,
      gateway,
    );
  }

  void type(EditCategoryBudgetCubit cubit, String keys) {
    for (final String k in keys.split('')) {
      cubit.keyPressed(k);
    }
  }

  setUpAll(() => registerFallbackValue(0));

  group('input', () {
    test('starts empty for a category without budget and cannot save', () {
      final EditCategoryBudgetCubit cubit = build();
      expect(cubit.state.amountInput, '');
      expect(cubit.state.hasExistingLimit, isFalse);
      expect(cubit.canSave, isFalse);
    });

    test('starts with the current budget when there is one', () {
      final EditCategoryBudgetCubit cubit = build(budget: 12050);
      expect(cubit.state.amountInput, '120,50');
      expect(cubit.state.hasExistingLimit, isTrue);
      expect(cubit.parsedAmount, 12050);
      expect(cubit.canSave, isTrue);
    });

    test('typing builds an amount, backspace and clear edit it', () {
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '250');
      expect(cubit.state.amountInput, '250');
      cubit.keyPressed(',');
      type(cubit, '75');
      expect(cubit.state.amountInput, '250,75');
      expect(cubit.parsedAmount, 25075);
      type(cubit, '9'); // third decimal ignored
      expect(cubit.state.amountInput, '250,75');
      cubit.keyPressed('backspace');
      expect(cubit.state.amountInput, '250,7');
      cubit.keyPressed('clear');
      expect(cubit.state.amountInput, '');
      expect(cubit.canSave, isFalse);
    });

    test('a leading decimal comma becomes 0,', () {
      final EditCategoryBudgetCubit cubit = build();
      cubit.keyPressed(',');
      expect(cubit.state.amountInput, '0,');
      type(cubit, '5');
      expect(cubit.parsedAmount, 50);
    });

    test('zero cannot be saved', () {
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '0');
      expect(cubit.canSave, isFalse);
    });

    test('JPY has no decimals', () {
      final EditCategoryBudgetCubit cubit = build(currency: 'JPY');
      cubit.keyPressed(',');
      expect(cubit.state.amountInput, '');
      type(cubit, '5000');
      expect(cubit.parsedAmount, 5000);
    });
  });

  group('save', () {
    test('saves the typed amount and finishes', () async {
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '200');
      await cubit.save();
      verify(() => setBudget('c1', 20000)).called(1);
      expect(cubit.state.done, isTrue);
      expect(cubit.state.saving, isFalse);
      expect(cubit.state.failed, isFalse);
    });

    test(
      'asks for notification permission when budget alerts are on',
      () async {
        final EditCategoryBudgetCubit cubit = build();
        type(cubit, '200');
        await cubit.save();
        expect(gateway.requestPermissionCallCount, 1);
      },
    );

    test('does not ask for permission when the device switch is off', () async {
      prefs.isEnabled = false;
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '200');
      await cubit.save();
      expect(gateway.requestPermissionCallCount, 0);
      expect(cubit.state.done, isTrue);
    });

    test('a failure keeps the sheet open with an error, and typing clears '
        'it', () async {
      when(() => setBudget(any(), any())).thenThrow(StateError('db'));
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '200');
      await cubit.save();
      expect(cubit.state.failed, isTrue);
      expect(cubit.state.done, isFalse);
      expect(cubit.state.saving, isFalse);
      expect(gateway.requestPermissionCallCount, 0);

      cubit.keyPressed('1');
      expect(cubit.state.failed, isFalse);
    });

    test('save with nothing typed does nothing', () async {
      final EditCategoryBudgetCubit cubit = build();
      await cubit.save();
      verifyNever(() => setBudget(any(), any()));
      expect(cubit.state.done, isFalse);
    });

    test('while saving, keys and a second save are ignored', () async {
      final Completer<void> gate = Completer<void>();
      when(() => setBudget(any(), any())).thenAnswer((_) => gate.future);
      final EditCategoryBudgetCubit cubit = build();
      type(cubit, '200');
      final Future<void> first = cubit.save();
      expect(cubit.state.saving, isTrue);
      expect(cubit.canSave, isFalse);
      cubit.keyPressed('9');
      expect(cubit.state.amountInput, '200');
      await cubit.save();
      gate.complete();
      await first;
      verify(() => setBudget('c1', 20000)).called(1);
      expect(cubit.state.done, isTrue);
    });
  });

  group('remove', () {
    test('clears the budget with null and finishes', () async {
      final EditCategoryBudgetCubit cubit = build(budget: 5000);
      await cubit.remove();
      verify(() => setBudget('c1', null)).called(1);
      expect(cubit.state.done, isTrue);
      expect(gateway.requestPermissionCallCount, 0);
    });

    test('is a no-op without an existing budget', () async {
      final EditCategoryBudgetCubit cubit = build();
      await cubit.remove();
      verifyNever(() => setBudget(any(), any()));
      expect(cubit.state.done, isFalse);
    });

    test('a failure is reported and can be retried', () async {
      when(() => setBudget(any(), any())).thenThrow(StateError('db'));
      final EditCategoryBudgetCubit cubit = build(budget: 5000);
      await cubit.remove();
      expect(cubit.state.failed, isTrue);
      expect(cubit.state.removing, isFalse);
      when(() => setBudget(any(), any())).thenAnswer((_) async {});
      await cubit.remove();
      expect(cubit.state.done, isTrue);
    });
  });
}
