import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart' hide test;
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:twogether_app/features/finance/presentation/widgets/recurring_form_actions.dart';

/// Reproduces "recurring rule materialises only after relaunch": before
/// the fix, `saveRule` only wrote the `RecurringRule` row — a rule whose
/// first run is today only produced a `Transaction` once
/// `RecurringMaterializer.run()` happened to run again (app
/// launch/resume). It must now materialise synchronously as part of
/// saving, matching `RecurringCubit.setRuleActive(true)`'s identical
/// fix (see `recurring_cubit_test.dart`).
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

  test(
    'saveRule (new rule) with a first run of today creates its '
    'transaction immediately, without a separate materializer call',
    () async {
      final FinanceRepository repository = getIt<FinanceRepository>();
      final Category category = await repository.addCategory(
        name: 'Rent',
        icon: '🏠',
        color: '#4A6B5D',
        kind: CategoryKind.expense,
      );

      await saveRule(
        existing: null,
        amount: 5000,
        type: TransactionType.expense,
        isFund: false,
        categoryId: category.id,
        paidBy: Payer.shared,
        frequency: Frequency.monthly,
        nextRunOn: DateTime.now(),
      );

      final List<Transaction> transactions = await repository
          .watchTransactions()
          .first;
      expect(
        transactions,
        hasLength(1),
        reason:
            'the rule\'s first occurrence must be materialised as part '
            'of saving, not left for the next app launch/resume',
      );
      expect(transactions.single.amount, 5000);
      expect(transactions.single.categoryId, category.id);
    },
  );
}
