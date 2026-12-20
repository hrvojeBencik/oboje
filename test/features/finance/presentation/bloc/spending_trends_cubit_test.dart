import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/finance/domain/entities/category.dart';
import 'package:oboje_app/features/finance/domain/entities/transaction.dart';
import 'package:oboje_app/features/finance/domain/repositories/finance_repository.dart';
import 'package:oboje_app/features/finance/domain/spending_trends.dart';
import 'package:oboje_app/features/finance/presentation/bloc/spending_trends_cubit.dart';

class _MockFinanceRepository extends Mock implements FinanceRepository {}

Category _cat(String id, String name) => Category(
  id: id,
  name: name,
  icon: 'cart',
  color: '#4A6B5D',
  kind: CategoryKind.expense,
);

Transaction _exp(
  String id,
  int amount,
  DateTime on, {
  String categoryId = 'c1',
}) => Transaction(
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

  late _MockFinanceRepository repo;
  late StreamController<List<Transaction>> rangeCtrl;
  late StreamController<List<Category>> catCtrl;
  late List<({String type, Map<String, Object?>? props, num? value})> events;
  final DateTime now = DateTime(2026, 6, 15);

  SpendingTrendsCubit buildCubit() =>
      SpendingTrendsCubit(repo, FixedClock(now));

  setUp(() {
    repo = _MockFinanceRepository();
    rangeCtrl = StreamController<List<Transaction>>.broadcast();
    catCtrl = StreamController<List<Category>>.broadcast();
    when(
      () => repo.watchExpensesInRange(
        from: any(named: 'from'),
        toExclusive: any(named: 'toExclusive'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((_) => rangeCtrl.stream);
    when(() => repo.watchCategories()).thenAnswer((_) => catCtrl.stream);

    events = <({String type, Map<String, Object?>? props, num? value})>[];
    Analytics.debugRecorder = events.add;
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await rangeCtrl.close();
    await catCtrl.close();
  });

  Future<void> pump() => Future<void>.delayed(Duration.zero);

  test('computes 6-month average, top-5 categories, toggles 6/12, filters '
      'category, and tracks all trends events once', () async {
    final SpendingTrendsCubit cubit = buildCubit()..start();
    await pump();

    final List<Category> cats = <Category>[
      for (int i = 1; i <= 6; i++) _cat('c$i', 'Cat $i'),
    ];
    final List<Transaction> txns = <Transaction>[
      // June (current): €300 in c1, €100 in c2.
      _exp('t1', 30000, DateTime(2026, 6, 5), categoryId: 'c1'),
      _exp('t2', 10000, DateTime(2026, 6, 8), categoryId: 'c2'),
      // May: €200 in c3, €80 in c4, €50 in c5, €10 in c6.
      _exp('t3', 20000, DateTime(2026, 5, 1), categoryId: 'c3'),
      _exp('t4', 8000, DateTime(2026, 5, 2), categoryId: 'c4'),
      _exp('t5', 5000, DateTime(2026, 5, 3), categoryId: 'c5'),
      _exp('t6', 1000, DateTime(2026, 5, 4), categoryId: 'c6'),
      // Jan: €120 in c1.
      _exp('t7', 12000, DateTime(2026, 1, 15), categoryId: 'c1'),
    ];

    catCtrl.add(cats);
    rangeCtrl.add(txns);
    await pump();

    final SpendingTrends initial = (cubit.state as SpendingTrendsLoaded).trends;
    expect(initial.rangeMonths, 6);
    expect(initial.months, hasLength(6));
    // Sum = 300+100+200+80+50+10+120 = 86000; average = round(86000/6) = 14333.
    expect(initial.average, 14333);
    // June spend = 40000 -> more than average by 25667.
    expect(initial.comparisonKind, TrendsComparisonKind.more);
    expect(initial.differenceFromAverage, 40000 - 14333);
    // Top 5 categories exclude c6 (smallest).
    expect(initial.topCategories.map((c) => c.id).toList(), <String>[
      'c1',
      'c3',
      'c2',
      'c4',
      'c5',
    ]);

    // Filter to c1: total = 30000 (Jun) + 12000 (Jan) = 42000 -> avg = 7000.
    cubit.selectCategory('c1');
    final SpendingTrends filtered =
        (cubit.state as SpendingTrendsLoaded).trends;
    expect(filtered.selectedCategoryId, 'c1');
    expect(filtered.average, 7000);
    expect(filtered.focusAmount, 30000);

    // Back to All.
    cubit.selectCategory(null);
    expect(
      (cubit.state as SpendingTrendsLoaded).trends.selectedCategoryId,
      isNull,
    );

    // Switch to 12 months.
    cubit.setRange(12);
    catCtrl.add(cats);
    rangeCtrl.add(txns);
    await pump();
    final SpendingTrends twelve = (cubit.state as SpendingTrendsLoaded).trends;
    expect(twelve.rangeMonths, 12);
    expect(twelve.months, hasLength(12));

    // Month tap analytics.
    cubit.trackMonthTapped();

    // `trends.viewed` fired ONCE despite multiple updates/re-subscriptions.
    expect(
      events.where((e) => e.type == AnalyticsEvent.trendsViewed),
      hasLength(1),
    );
    expect(
      events
          .map((e) => <String, Object?>{'type': e.type, 'props': e.props})
          .toList(),
      equals(<Map<String, Object?>>[
        <String, Object?>{
          'type': AnalyticsEvent.trendsViewed,
          'props': <String, Object?>{'range': 6},
        },
        <String, Object?>{
          'type': AnalyticsEvent.trendsFiltered,
          'props': <String, Object?>{'scope': 'category'},
        },
        <String, Object?>{
          'type': AnalyticsEvent.trendsFiltered,
          'props': <String, Object?>{'scope': 'all'},
        },
        <String, Object?>{
          'type': AnalyticsEvent.trendsRangeChanged,
          'props': <String, Object?>{'range': 12},
        },
        <String, Object?>{
          'type': AnalyticsEvent.trendsMonthTapped,
          'props': null,
        },
      ]),
    );

    await cubit.close();
  });

  List<String> eventNames() => <String>[for (final e in events) e.type];

  Future<SpendingTrendsCubit> loaded(
    List<Transaction> txns, {
    List<Category>? cats,
    DateTime? focusMonth,
  }) async {
    final SpendingTrendsCubit cubit = buildCubit()
      ..start(focusMonth: focusMonth);
    await pump();
    catCtrl.add(
      cats ?? <Category>[_cat('c1', 'Groceries'), _cat('c2', 'Dining')],
    );
    rangeCtrl.add(txns);
    await pump();
    return cubit;
  }

  SpendingTrends trendsOf(SpendingTrendsCubit cubit) =>
      (cubit.state as SpendingTrendsLoaded).trends;

  test(
    'trends.viewed waits for data and fires once per visit with range 6',
    () async {
      final SpendingTrendsCubit cubit = buildCubit()..start();
      await pump();
      expect(cubit.state, isA<SpendingTrendsLoading>());
      expect(eventNames(), isEmpty);

      catCtrl.add(<Category>[_cat('c1', 'Groceries')]);
      rangeCtrl.add(<Transaction>[_exp('a', 100, DateTime(2026, 6, 2))]);
      await pump();
      rangeCtrl.add(<Transaction>[_exp('a', 200, DateTime(2026, 6, 2))]);
      await pump();
      cubit.setFocusMonth(DateTime(2026, 5));
      cubit.selectCategory('c1');
      cubit.setRange(12);
      await pump();

      expect(
        events
            .where((e) => e.type == AnalyticsEvent.trendsViewed)
            .map((e) => e.props),
        <Map<String, Object?>>[
          <String, Object?>{'range': 6},
        ],
      );
      await cubit.close();

      // A new visit (a new cubit) reports again.
      final SpendingTrendsCubit second = buildCubit()..start();
      await pump();
      catCtrl.add(<Category>[_cat('c1', 'Groceries')]);
      rangeCtrl.add(const <Transaction>[]);
      await pump();
      expect(
        events.where((e) => e.type == AnalyticsEvent.trendsViewed),
        hasLength(2),
      );
      await second.close();
    },
  );

  test('range change tracks once per real change and ignores repeats and '
      'unsupported values', () async {
    final SpendingTrendsCubit cubit = await loaded(const <Transaction>[]);
    events.clear();

    cubit.setRange(6); // already 6
    cubit.setRange(3); // not offered
    expect(eventNames(), isEmpty);

    cubit.setRange(12);
    catCtrl.add(<Category>[_cat('c1', 'Groceries')]);
    rangeCtrl.add(const <Transaction>[]);
    await pump();
    cubit.setRange(12);
    cubit.setRange(6);
    await pump();

    expect(
      events.map((e) => (e.type, e.props?['range'])).toList(),
      <(String, Object?)>[
        (AnalyticsEvent.trendsRangeChanged, 12),
        (AnalyticsEvent.trendsRangeChanged, 6),
      ],
    );
    await cubit.close();
  });

  test('range toggle resubscribes to a window of 6 or 12 months', () async {
    final List<DateTime> froms = <DateTime>[];
    when(
      () => repo.watchExpensesInRange(
        from: any(named: 'from'),
        toExclusive: any(named: 'toExclusive'),
        categoryId: any(named: 'categoryId'),
      ),
    ).thenAnswer((Invocation inv) {
      froms.add(inv.namedArguments[#from] as DateTime);
      expect(inv.namedArguments[#toExclusive] as DateTime, DateTime(2026, 7));
      return rangeCtrl.stream;
    });
    final SpendingTrendsCubit cubit = buildCubit()..start();
    await pump();
    cubit.setRange(12);
    await pump();
    expect(froms, <DateTime>[DateTime(2026, 1), DateTime(2025, 7)]);
    await cubit.close();
  });

  test('filter tracks all/category scope only when it changes', () async {
    final SpendingTrendsCubit cubit = await loaded(<Transaction>[
      _exp('a', 100, DateTime(2026, 6, 2)),
    ]);
    events.clear();
    cubit.selectCategory(null); // already All
    expect(eventNames(), isEmpty);
    cubit.selectCategory('c1');
    cubit.selectCategory('c1');
    cubit.selectCategory(null);
    expect(
      events.map((e) => (e.type, e.props?['scope'])).toList(),
      <(String, Object?)>[
        (AnalyticsEvent.trendsFiltered, 'category'),
        (AnalyticsEvent.trendsFiltered, 'all'),
      ],
    );
    await cubit.close();
  });

  test('filter does not leak a category name or id into analytics', () async {
    final SpendingTrendsCubit cubit = await loaded(<Transaction>[
      _exp('a', 100, DateTime(2026, 6, 2)),
    ]);
    events.clear();
    cubit.selectCategory('c1');
    cubit.trackMonthTapped();
    expect(
      events.map((e) => e.props.toString()).join(),
      isNot(anyOf(contains('c1'), contains('Groceries'))),
    );
    await cubit.close();
  });

  test(
    'a filter that has no spend in the new range falls back to All',
    () async {
      final SpendingTrendsCubit cubit = await loaded(<Transaction>[
        _exp('a', 100, DateTime(2026, 6, 2)),
        _exp('b', 900, DateTime(2025, 8, 2), categoryId: 'c2'),
      ]);
      cubit.setRange(12);
      catCtrl.add(<Category>[_cat('c1', 'Groceries'), _cat('c2', 'Dining')]);
      rangeCtrl.add(<Transaction>[
        _exp('a', 100, DateTime(2026, 6, 2)),
        _exp('b', 900, DateTime(2025, 8, 2), categoryId: 'c2'),
      ]);
      await pump();
      cubit.selectCategory('c2');
      expect(trendsOf(cubit).selectedCategoryId, 'c2');

      cubit.setRange(6);
      catCtrl.add(<Category>[_cat('c1', 'Groceries'), _cat('c2', 'Dining')]);
      rangeCtrl.add(<Transaction>[_exp('a', 100, DateTime(2026, 6, 2))]);
      await pump();
      expect(trendsOf(cubit).selectedCategoryId, isNull);
      expect(trendsOf(cubit).months.last.total, 100);
      await cubit.close();
    },
  );

  test('tapping a month moves the focus and the average comparison without '
      'a new query', () async {
    final SpendingTrendsCubit cubit = await loaded(<Transaction>[
      _exp('a', 3000, DateTime(2026, 6, 2)),
      _exp('b', 600, DateTime(2026, 3, 2)),
    ]);
    verify(
      () => repo.watchExpensesInRange(
        from: any(named: 'from'),
        toExclusive: any(named: 'toExclusive'),
        categoryId: any(named: 'categoryId'),
      ),
    ).called(1);

    // Average over March..June (4 months) is 900; June is 2100 above it.
    expect(trendsOf(cubit).average, 900);
    expect(trendsOf(cubit).comparisonKind, TrendsComparisonKind.more);
    expect(trendsOf(cubit).differenceFromAverage, 2100);

    cubit.setFocusMonth(DateTime(2026, 3, 14));
    expect(trendsOf(cubit).focusMonth, DateTime(2026, 3));
    expect(trendsOf(cubit).focusAmount, 600);
    expect(trendsOf(cubit).comparisonKind, TrendsComparisonKind.less);
    expect(trendsOf(cubit).differenceFromAverage, 300);

    cubit.setFocusMonth(DateTime(2026, 4));
    expect(trendsOf(cubit).comparisonKind, TrendsComparisonKind.less);
    expect(trendsOf(cubit).differenceFromAverage, 900);

    await cubit.close();
  });

  test('starting on an earlier month focuses it', () async {
    final SpendingTrendsCubit cubit = await loaded(<Transaction>[
      _exp('a', 3000, DateTime(2026, 6, 2)),
      _exp('b', 600, DateTime(2026, 4, 2)),
    ], focusMonth: DateTime(2026, 4, 20));
    expect(trendsOf(cubit).focusMonth, DateTime(2026, 4));
    expect(trendsOf(cubit).focusAmount, 600);
    expect(trendsOf(cubit).currentMonth, DateTime(2026, 6));
    await cubit.close();
  });

  test(
    'trends are loaded even when the current month has no spending',
    () async {
      final SpendingTrendsCubit cubit = await loaded(<Transaction>[
        _exp('a', 900, DateTime(2026, 5, 2)),
      ]);
      expect(cubit.state, isA<SpendingTrendsLoaded>());
      expect(trendsOf(cubit).focusAmount, 0);
      expect(trendsOf(cubit).isEmpty, isFalse);
      expect(trendsOf(cubit).comparisonKind, TrendsComparisonKind.less);
      await cubit.close();
    },
  );

  test('no spending at all is loaded and empty, not an error', () async {
    final SpendingTrendsCubit cubit = await loaded(const <Transaction>[]);
    expect(trendsOf(cubit).isEmpty, isTrue);
    expect(trendsOf(cubit).months, hasLength(6));
    await cubit.close();
  });

  test('deleted rows and settlement spending disappear on the next '
      'emission', () async {
    final SpendingTrendsCubit cubit = await loaded(
      <Transaction>[
        _exp('a', 900, DateTime(2026, 6, 2)),
        _exp('b', 400, DateTime(2026, 6, 3), categoryId: 'sys'),
      ],
      cats: <Category>[
        _cat('c1', 'Groceries'),
        const Category(
          id: 'sys',
          name: 'Settle up',
          icon: 'wallet',
          color: '#4A6B5D',
          kind: CategoryKind.expense,
        ),
      ],
    );
    expect(trendsOf(cubit).months.last.total, 900);
    rangeCtrl.add(const <Transaction>[]);
    await pump();
    expect(trendsOf(cubit).isEmpty, isTrue);
    await cubit.close();
  });

  test('a stream error shows the error state', () async {
    final SpendingTrendsCubit cubit = buildCubit()..start();
    await pump();
    rangeCtrl.addError(StateError('db closed'));
    catCtrl.add(<Category>[_cat('c1', 'Groceries')]);
    await pump();
    expect(cubit.state, isA<SpendingTrendsError>());
    await cubit.close();
  });
}
