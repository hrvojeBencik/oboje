// Time-zone sensitive: `occurred_on` is local midnight, so the 1st of a month
// must stay in its month in every zone. Also run it as
//   TZ=Europe/Belgrade flutter test <this file>
//   TZ=America/New_York flutter test <this file>
//   TZ=Pacific/Auckland flutter test <this file>
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/data/repositories/drift_finance_repository.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/spending_trends.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_monthly_totals_use_case.dart';

void main() {
  late AppDatabase db;
  late DriftFinanceRepository repo;
  late WatchMonthlyTotalsUseCase useCase;
  late Category groceries;
  late Category dining;

  setUp(() async {
    db = AppDatabase.forTesting();
    final CurrentPartnership current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    repo = DriftFinanceRepository(
      db,
      current,
      FixedClock(DateTime(2026, 6, 15)),
    );
    useCase = WatchMonthlyTotalsUseCase(repo);
    groceries = await repo.addCategory(
      name: 'Groceries',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    dining = await repo.addCategory(
      name: 'Dining',
      icon: 'cart',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<String> add(
    int amount,
    DateTime on, {
    Category? category,
    TransactionType type = TransactionType.expense,
  }) async => (await repo.addTransaction(
    amount: amount,
    type: type,
    categoryId: (category ?? groceries).id,
    paidBy: Payer.user1,
    occurredOn: on,
  )).id;

  Future<SpendingTrends> trends({
    int range = 6,
    String? category,
    DateTime? focus,
  }) => useCase(
    currentMonth: DateTime(2026, 6, 20),
    rangeMonths: range,
    selectedCategoryId: category,
    focusMonth: focus,
  ).first;

  List<int> totals(SpendingTrends t) => <int>[
    for (final MonthlySpend m in t.months) m.total,
  ];

  test('runs in the zone the file was started with', () {
    final String? tz = Platform.environment['TZ'];
    if (tz == null) return;
    final Map<String, (int, int)> expectedOffsetHours = <String, (int, int)>{
      'Europe/Belgrade': (1, 2),
      'America/New_York': (-5, -4),
      'Pacific/Auckland': (13, 12),
    };
    final (int, int)? hours = expectedOffsetHours[tz];
    if (hours == null) return;
    expect(DateTime(2026, 1, 1).timeZoneOffset.inHours, hours.$1);
    expect(DateTime(2026, 6, 1).timeZoneOffset.inHours, hours.$2);
  });

  test('every month has its 1st and its last day counted in that month, '
      'whatever the time zone', () async {
    // One expense on the 1st and one on the last day of Jan..Jun 2026.
    final List<DateTime> lastDays = <DateTime>[
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 28),
      DateTime(2026, 3, 31),
      DateTime(2026, 4, 30),
      DateTime(2026, 5, 31),
      DateTime(2026, 6, 30),
    ];
    for (int m = 1; m <= 6; m++) {
      await add(100, DateTime(2026, m, 1));
      await add(10, lastDays[m - 1]);
    }
    final SpendingTrends t = await trends();
    expect(totals(t), <int>[110, 110, 110, 110, 110, 110]);
    expect(t.months.first.month, DateTime(2026, 1));
    // The same through the DAO query.
    expect(
      <int>[
        for (final m
            in await db.financeDao
                .watchMonthlyTotals(
                  'p1',
                  fromMonth: DateTime(2026, 1),
                  monthCount: 6,
                )
                .first)
          m.total,
      ],
      <int>[110, 110, 110, 110, 110, 110],
    );
  });

  test(
    'the first day of the oldest month is in; the day before is out',
    () async {
      await add(7, DateTime(2025, 12, 31));
      await add(5, DateTime(2026, 1, 1));
      await add(9, DateTime(2026, 7, 1));
      final SpendingTrends t = await trends();
      expect(totals(t), <int>[5, 0, 0, 0, 0, 0]);
      final SpendingTrends twelve = await trends(range: 12);
      expect(twelve.months.first.month, DateTime(2025, 7));
      expect(twelve.months[5].total, 7);
      expect(twelve.months[6].total, 5);
      expect(twelve.months.last.total, 0);
    },
  );

  test('empty months are zero and the 12 range has 12 buckets', () async {
    await add(100, DateTime(2026, 3, 9));
    final SpendingTrends t = await trends(range: 12);
    expect(t.months, hasLength(12));
    expect(t.months.where((MonthlySpend m) => m.total == 0), hasLength(11));
  });

  test('category filter keeps one category; chips list both', () async {
    await add(100, DateTime(2026, 6, 1));
    await add(40, DateTime(2026, 6, 2), category: dining);
    final SpendingTrends all = await trends();
    final SpendingTrends only = await trends(category: dining.id);
    expect(all.months.last.total, 140);
    expect(only.months.last.total, 40);
    expect(all.topCategories.map((TrendsCategoryOption o) => o.name), <String>[
      'Groceries',
      'Dining',
    ]);
  });

  test('deleted rows, income and fund moves are ignored', () async {
    final String gone = await add(500, DateTime(2026, 6, 4));
    await add(300, DateTime(2026, 6, 5), type: TransactionType.income);
    await add(100, DateTime(2026, 6, 6));
    await repo.deleteTransaction(gone);
    final SpendingTrends t = await trends();
    expect(t.months.last.total, 100);
  });

  test('settlements and the Settle up category are ignored', () async {
    final Category settle = await repo.addCategory(
      name: 'Settle up',
      icon: 'wallet',
      color: '#4A6B5D',
      kind: CategoryKind.expense,
    );
    await add(900, DateTime(2026, 6, 4), category: settle);
    await add(100, DateTime(2026, 6, 6));
    final SpendingTrends t = await trends();
    expect(t.months.last.total, 100);
    expect(t.topCategories.map((TrendsCategoryOption o) => o.id), <String>[
      groceries.id,
    ]);
  });

  test('a new expense re-emits the updated totals', () async {
    final Stream<SpendingTrends> stream = useCase(
      currentMonth: DateTime(2026, 6),
      rangeMonths: 6,
    );
    final List<int> latest = <int>[];
    final sub = stream.listen(
      (SpendingTrends t) => latest.add(t.months.last.total),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await add(250, DateTime(2026, 6, 3));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await sub.cancel();
    expect(latest.first, 0);
    expect(latest.last, 250);
  });
}
