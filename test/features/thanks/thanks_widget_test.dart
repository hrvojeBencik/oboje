import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' show Environment;
import 'package:oboje_app/core/db/converters.dart' show Payer, TransactionType;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_cubit.dart';
import 'package:oboje_app/features/finance/presentation/bloc/add_transaction_prefill.dart';
import 'package:oboje_app/features/thanks/domain/thanks_repository.dart';
import 'package:oboje_app/features/thanks/domain/thanks_target.dart';
import 'package:oboje_app/features/thanks/presentation/bloc/thanks_cubit.dart';
import 'package:oboje_app/features/thanks/presentation/widgets/thanks_button.dart';

import '../../shared/widgets/theme_harness.dart';
import '../../support/haptics_recorder.dart';

class _FakeThanksRepository implements ThanksRepository {
  final StreamController<Set<String>> controller =
      StreamController<Set<String>>.broadcast();
  final List<({ThanksKind kind, String targetId, String? label})> calls = [];
  final Set<String> sent = <String>{};

  @override
  Stream<Set<String>> watchSentKeys() async* {
    yield Set<String>.of(sent);
    yield* controller.stream;
  }

  @override
  Future<void> thank({
    required ThanksKind kind,
    required String targetId,
    String? label,
  }) async {
    calls.add((kind: kind, targetId: targetId, label: label));
    sent.add(thanksKey(kind, targetId));
    controller.add(Set<String>.of(sent));
  }

  Future<void> dispose() => controller.close();
}

void main() {
  group('ThanksCubit', () {
    late _FakeThanksRepository repo;
    late ThanksCubit cubit;

    setUp(() {
      repo = _FakeThanksRepository();
      cubit = ThanksCubit(repo);
    });

    tearDown(() async {
      await cubit.close();
      await repo.dispose();
    });

    test('follows watched target and thanks once optimistically', () async {
      cubit.watch(ThanksKind.transaction, 'tx1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isFalse);

      await cubit.thank(ThanksKind.transaction, 'tx1', label: 'Dinner');
      expect(cubit.state, isTrue);
      expect(repo.calls, hasLength(1));
      expect(repo.calls.single.label, 'Dinner');

      // Second tap is a no-op.
      await cubit.thank(ThanksKind.transaction, 'tx1', label: 'Dinner');
      expect(repo.calls, hasLength(1));
    });

    test('updates when another device syncs a thank-you', () async {
      cubit.watch(ThanksKind.event, 'e1');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isFalse);

      repo.controller.add({'event:e1'});
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isTrue);
    });
  });

  group('ThanksButton', () {
    testBothThemes('tapping fires haptic, callback, and flips to Thanked', (
      WidgetTester tester,
      Brightness brightness,
    ) async {
      final List<String> haptics = recordHaptics(tester);
      int taps = 0;

      await pumpThemed(
        tester,
        ThanksButton(thanked: false, onThanks: () => taps++),
        brightness: brightness,
      );

      expect(find.text('Thanks'), findsOneWidget);
      expect(find.text('Thanked'), findsNothing);

      await tester.tap(find.byKey(const Key('thanksButton')));
      await tester.pumpAndSettle();

      expect(taps, 1);
      expect(haptics, hasLength(1));
      expect(find.text('Thanked'), findsOneWidget);

      // Tapping again does nothing.
      await tester.tap(find.byKey(const Key('thanksButton')));
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(haptics, hasLength(1));
    });
  });

  group('AddTransactionCubit.canThankPartner', () {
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

    tearDown(() => getIt.reset());

    Transaction tx({
      TransactionType type = TransactionType.expense,
      Payer paidBy = Payer.user2,
      String createdBy = 'u2',
    }) => Transaction(
      id: 't1',
      amount: 1500,
      type: type,
      categoryId: 'c1',
      paidBy: paidBy,
      occurredOn: DateTime(2026, 12, 1),
      createdBy: createdBy,
      updatedAt: DateTime(2026, 12, 1),
    );

    test('true for expense paid by partner even if I logged it', () async {
      final cubit = getIt<AddTransactionCubit>(
        param1: AddTransactionPrefill.existing(
          tx(paidBy: Payer.user2, createdBy: 'u1'),
        ),
      );
      expect(cubit.canThankPartner, isTrue);
      await cubit.close();
    });

    test('true for shared expense logged by partner', () async {
      final cubit = getIt<AddTransactionCubit>(
        param1: AddTransactionPrefill.existing(
          tx(paidBy: Payer.shared, createdBy: 'u2'),
        ),
      );
      expect(cubit.canThankPartner, isTrue);
      await cubit.close();
    });

    test('false when I paid, when income, when new, or when solo', () async {
      final myPaid = getIt<AddTransactionCubit>(
        param1: AddTransactionPrefill.existing(
          tx(paidBy: Payer.user1, createdBy: 'u2'),
        ),
      );
      expect(myPaid.canThankPartner, isFalse);
      await myPaid.close();

      final income = getIt<AddTransactionCubit>(
        param1: AddTransactionPrefill.existing(
          tx(type: TransactionType.income, paidBy: Payer.user2),
        ),
      );
      expect(income.canThankPartner, isFalse);
      await income.close();

      final fresh = getIt<AddTransactionCubit>();
      expect(fresh.canThankPartner, isFalse);
      await fresh.close();

      getIt<CurrentPartnership>().set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: null,
        currency: 'EUR',
        user1Id: 'u1',
      );
      final solo = getIt<AddTransactionCubit>(
        param1: AddTransactionPrefill.existing(tx()),
      );
      expect(solo.canThankPartner, isFalse);
      await solo.close();
    });
  });
}
