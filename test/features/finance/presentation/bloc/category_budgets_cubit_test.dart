import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/plus/plus_access.dart';
import 'package:oboje_app/core/plus/store_entitlement.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/features/finance/domain/category_budget.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/monthly_budget.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart';
import 'package:oboje_app/features/finance/presentation/bloc/category_budgets_cubit.dart';
import 'package:oboje_app/core/util/clock.dart';

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

class _MockWatchMonth extends Mock implements WatchMonthTransactionsUseCase {}

class _MutableClock implements Clock {
  _MutableClock(this.current);
  DateTime current;

  @override
  DateTime now() => current;
}

Category _cat(String id, String name, {int? budget}) => Category(
  id: id,
  name: name,
  icon: 'cart',
  color: '#4A6B5D',
  kind: CategoryKind.expense,
  monthlyBudgetMinor: budget,
);

Transaction _exp(String id, int amount, DateTime on, String categoryId) =>
    Transaction(
      id: id,
      amount: amount,
      type: TransactionType.expense,
      categoryId: categoryId,
      paidBy: Payer.user1,
      occurredOn: on,
      createdBy: 'u1',
      updatedAt: on,
    );

void main() {
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  late _MockWatchCategories watchCategories;
  late _MockWatchMonth watchMonth;
  late StreamController<List<Category>> catCtrl;
  late Map<int, StreamController<List<Transaction>>> monthCtrls;
  late PlusAccess plus;
  late _MutableClock clock;
  late CategoryBudgetsCubit cubit;

  Future<void> pump() => Future<void>.delayed(const Duration(milliseconds: 10));
  int key(DateTime m) => m.year * 12 + m.month;

  setUp(() {
    watchCategories = _MockWatchCategories();
    watchMonth = _MockWatchMonth();
    catCtrl = StreamController<List<Category>>.broadcast();
    monthCtrls = <int, StreamController<List<Transaction>>>{};
    clock = _MutableClock(DateTime(2026, 5, 15, 10));
    plus = PlusAccess(CurrentPartnership(), clock, StoreEntitlement())
      ..debugGrant = true;
    when(() => watchCategories()).thenAnswer((_) => catCtrl.stream);
    when(() => watchMonth(any())).thenAnswer((Invocation inv) {
      final DateTime m = inv.positionalArguments.first as DateTime;
      return (monthCtrls[key(m)] ??=
              StreamController<List<Transaction>>.broadcast())
          .stream;
    });
    cubit = CategoryBudgetsCubit(watchCategories, watchMonth, plus, clock);
  });

  tearDown(() async {
    await cubit.close();
    await catCtrl.close();
    for (final StreamController<List<Transaction>> c in monthCtrls.values) {
      await c.close();
    }
  });

  StreamController<List<Transaction>> month(DateTime m) => monthCtrls[key(m)]!;

  test('starts empty and emits budgeted categories closest to the limit '
      'first', () async {
    expect(cubit.state, isEmpty);
    cubit.start();
    await pump();
    catCtrl.add(<Category>[
      _cat('a', 'Low', budget: 10000),
      _cat('b', 'Over', budget: 10000),
      _cat('c', 'None'),
    ]);
    month(DateTime(2026, 5)).add(<Transaction>[
      _exp('1', 1000, DateTime(2026, 5, 2), 'a'),
      _exp('2', 12000, DateTime(2026, 5, 2), 'b'),
    ]);
    await pump();

    expect(
      cubit.state.map((CategoryBudgetProgress p) => p.category.id),
      <String>['b', 'a'],
    );
    expect(cubit.state.first.tone, MonthlyBudgetTone.over);
    expect(cubit.state.last.tone, MonthlyBudgetTone.normal);
  });

  test('is empty with no budgets at all', () async {
    cubit.start();
    await pump();
    catCtrl.add(<Category>[_cat('a', 'A')]);
    month(DateTime(2026, 5)).add(const <Transaction>[]);
    await pump();
    expect(cubit.state, isEmpty);
  });

  test('follows Plus live: empty when off, back when granted', () async {
    plus.debugGrant = false;
    cubit.start();
    await pump();
    catCtrl.add(<Category>[_cat('a', 'A', budget: 10000)]);
    month(DateTime(2026, 5)).add(const <Transaction>[]);
    await pump();
    expect(cubit.state, isEmpty);

    plus.debugGrant = true;
    await pump();
    expect(cubit.state, hasLength(1));

    plus.debugGrant = false;
    await pump();
    expect(cubit.state, isEmpty);
  });

  test(
    'updates when a budget is set, spend changes or a budget is cleared',
    () async {
      cubit.start();
      await pump();
      catCtrl.add(<Category>[_cat('a', 'A')]);
      month(DateTime(2026, 5)).add(const <Transaction>[]);
      await pump();
      expect(cubit.state, isEmpty);

      catCtrl.add(<Category>[_cat('a', 'A', budget: 10000)]);
      await pump();
      expect(cubit.state.single.spent, 0);

      month(DateTime(2026, 5))
          .add(<Transaction>[_exp('1', 8000, DateTime(2026, 5, 2), 'a')]);
      await pump();
      expect(cubit.state.single.tone, MonthlyBudgetTone.warning);

      catCtrl.add(<Category>[_cat('a', 'A')]);
      await pump();
      expect(cubit.state, isEmpty);
    },
  );

  test('moves to the new month on refresh after the date rolls over', () async {
    cubit.start();
    await pump();
    catCtrl.add(<Category>[_cat('a', 'A', budget: 10000)]);
    month(DateTime(2026, 5))
        .add(<Transaction>[_exp('1', 9000, DateTime(2026, 5, 2), 'a')]);
    await pump();
    expect(cubit.state.single.spent, 9000);

    cubit.refreshIfDateChanged(); // same month: nothing happens
    verify(() => watchMonth(any())).called(1);

    clock.current = DateTime(2026, 6, 1, 8);
    cubit.refreshIfDateChanged();
    await pump();
    catCtrl.add(<Category>[_cat('a', 'A', budget: 10000)]);
    month(DateTime(2026, 6)).add(const <Transaction>[]);
    await pump();
    expect(cubit.state.single.spent, 0);

    // The old month's stream no longer drives the card.
    month(DateTime(2026, 5))
        .add(<Transaction>[_exp('1', 9000, DateTime(2026, 5, 2), 'a')]);
    await pump();
    expect(cubit.state.single.spent, 0);
  });

  test('close stops listening to Plus and to the data', () async {
    cubit.start();
    await pump();
    await cubit.close();
    plus.debugGrant = false;
    catCtrl.add(<Category>[_cat('a', 'A', budget: 100)]);
    await pump();
    expect(cubit.isClosed, isTrue);
  });
}
