import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/core/db/app_database.dart';
import 'package:twogether_app/core/db/converters.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/util/clock.dart';
import 'package:twogether_app/features/finance/domain/entities/category.dart';
import 'package:twogether_app/features/finance/domain/entities/transaction.dart';
import 'package:twogether_app/features/finance/domain/spending_overview.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_categories_use_case.dart';
import 'package:twogether_app/features/finance/domain/usecases/watch_month_transactions_use_case.dart';
import 'package:twogether_app/features/finance/presentation/bloc/spending_overview_cubit.dart';
import 'package:twogether_app/features/finance/presentation/bloc/spending_overview_state.dart';

class _MockWatchMonth extends Mock implements WatchMonthTransactionsUseCase {}

class _MockWatchCategories extends Mock implements WatchCategoriesUseCase {}

Transaction _t(
  String id,
  int amount,
  DateTime on, {
  Payer paidBy = Payer.user1,
}) => Transaction(
  id: id,
  amount: amount,
  type: TransactionType.expense,
  categoryId: 'c1',
  paidBy: paidBy,
  occurredOn: on,
  createdBy: 'u1',
  updatedAt: on,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => registerFallbackValue(DateTime(2026)));

  late _MockWatchMonth watchMonth;
  late _MockWatchCategories watchCategories;
  late AppDatabase db;
  late CurrentPartnership current;
  late Map<int, StreamController<List<Transaction>>> months;
  late StreamController<List<Category>> categories;

  // "Now" is 15 March 2026; keys are year * 12 + month.
  final DateTime now = DateTime(2026, 3, 15, 12);
  int key(DateTime m) => m.year * 12 + m.month;

  SpendingOverviewCubit build() => SpendingOverviewCubit(
    watchMonth,
    watchCategories,
    FixedClock(now),
    current,
    db,
  );

  setUp(() {
    watchMonth = _MockWatchMonth();
    watchCategories = _MockWatchCategories();
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    months = {};
    categories = StreamController<List<Category>>.broadcast();
    when(() => watchMonth(any())).thenAnswer((Invocation i) {
      final DateTime m = i.positionalArguments.first as DateTime;
      return (months[key(m)] ??=
              StreamController<List<Transaction>>.broadcast())
          .stream;
    });
    when(() => watchCategories()).thenAnswer((_) => categories.stream);
  });

  tearDown(() async {
    await categories.close();
    for (final c in months.values) {
      await c.close();
    }
    await db.close();
  });

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  SpendingOverviewLoaded loaded(SpendingOverviewCubit cubit) =>
      cubit.state as SpendingOverviewLoaded;

  test(
    'starts on the current month with a previous-month comparison',
    () async {
      final SpendingOverviewCubit cubit = build()..start();
      await pump();
      months[key(DateTime(2026, 3))]!.add([
        _t('a', 8000, DateTime(2026, 3, 2)),
      ]);
      months[key(DateTime(2026, 2))]!.add([
        _t('b', 20000, DateTime(2026, 2, 2)),
      ]);
      categories.add(const <Category>[]);
      await pump();

      final SpendingOverviewLoaded s = loaded(cubit);
      expect(s.month, DateTime(2026, 3));
      expect(s.canGoNext, isFalse);
      expect(s.overview.total, 8000);
      expect((s.comparison as SpendLess).difference, 12000);
      await cubit.close();
    },
  );

  test('nextMonth never goes beyond the current month', () async {
    final SpendingOverviewCubit cubit = build()..start();
    await pump();
    months[key(DateTime(2026, 3))]!.add([]);
    months[key(DateTime(2026, 2))]!.add([]);
    categories.add(const <Category>[]);
    await pump();

    cubit.nextMonth();
    await pump();
    expect(loaded(cubit).month, DateTime(2026, 3));

    cubit.previousMonth();
    await pump();
    months[key(DateTime(2026, 2))]!.add([_t('a', 100, DateTime(2026, 2, 3))]);
    months[key(DateTime(2026, 1))]!.add([]);
    categories.add(const <Category>[]);
    await pump();
    expect(loaded(cubit).month, DateTime(2026, 2));
    expect(loaded(cubit).canGoNext, isTrue);

    cubit.nextMonth();
    await pump();
    expect(cubit.state, isA<SpendingOverviewLoaded>());
    await cubit.close();
  });

  test('a future initial month is clamped to the current month', () async {
    final SpendingOverviewCubit cubit = build()
      ..start(initialMonth: DateTime(2026, 8));
    await pump();
    months[key(DateTime(2026, 3))]!.add([]);
    months[key(DateTime(2026, 2))]!.add([]);
    categories.add(const <Category>[]);
    await pump();
    expect(loaded(cubit).month, DateTime(2026, 3));
    await cubit.close();
  });

  test('maps payers to me/partner and reacts to new expenses', () async {
    final SpendingOverviewCubit cubit = build()..start();
    await pump();
    final StreamController<List<Transaction>> now0 =
        months[key(DateTime(2026, 3))]!;
    months[key(DateTime(2026, 2))]!.add([]);
    categories.add(const <Category>[]);
    now0.add([_t('a', 500, DateTime(2026, 3, 1))]);
    await pump();
    expect(loaded(cubit).myPaid, 500);

    now0.add([
      _t('a', 500, DateTime(2026, 3, 1)),
      _t('b', 700, DateTime(2026, 3, 2), paidBy: Payer.user2),
    ]);
    await pump();
    expect(loaded(cubit).partnerPaid, 700);
    expect(loaded(cubit).overview.total, 1200);
    await cubit.close();
  });

  test('toggleCategory opens and closes a category', () async {
    final SpendingOverviewCubit cubit = build()..start();
    await pump();
    months[key(DateTime(2026, 3))]!.add([_t('a', 500, DateTime(2026, 3, 1))]);
    months[key(DateTime(2026, 2))]!.add([]);
    categories.add(const <Category>[]);
    await pump();

    cubit.toggleCategory('c1');
    expect(loaded(cubit).selectedCategoryId, 'c1');
    cubit.toggleCategory('c1');
    expect(loaded(cubit).selectedCategoryId, isNull);
    await cubit.close();
  });
}
