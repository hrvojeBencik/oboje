import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart' show RepeatRule;
import 'package:oboje_app/core/db/converters.dart' show ListType;
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/features/calendar/domain/entities/event.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_pinned_events_use_case.dart';
import 'package:oboje_app/features/calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import 'package:oboje_app/features/finance/domain/entities/month_summary.dart';
import 'package:oboje_app/features/finance/domain/usecases/watch_month_summary_use_case.dart';
import 'package:oboje_app/features/home/domain/partner_activity.dart';
import 'package:oboje_app/features/home/domain/usecases/watch_partner_activity_use_case.dart';
import 'package:oboje_app/features/home/presentation/bloc/home_cubit.dart';
import 'package:oboje_app/features/home/presentation/bloc/home_state.dart';
import 'package:oboje_app/features/lists/domain/entities/shopping_list.dart';
import 'package:oboje_app/features/lists/domain/usecases/watch_lists_use_case.dart';

class _MockWatchLists extends Mock implements WatchListsUseCase {}

class _MockWatchSummary extends Mock implements WatchMonthSummaryUseCase {}

class _MockWatchUpcoming extends Mock implements WatchUpcomingEventsUseCase {}

class _MockWatchPinned extends Mock implements WatchPinnedEventsUseCase {}

class _MockWatchActivity extends Mock implements WatchPartnerActivityUseCase {}

ShoppingList _list(
  String id, {
  int openCount = 0,
  int totalCount = 0,
  DateTime? updatedAt,
}) => ShoppingList(
  id: id,
  name: id,
  type: ListType.simple,
  position: 0,
  createdBy: 'u1',
  updatedAt: updatedAt ?? DateTime.utc(2026, 3, 1),
  openCount: openCount,
  totalCount: totalCount,
);

Event _event(
  String id, {
  required DateTime startsAt,
  bool isPinned = false,
  RepeatRule repeatRule = RepeatRule.never,
}) => Event(
  id: id,
  title: id,
  startsAt: startsAt,
  isPinned: isPinned,
  repeatRule: repeatRule,
  createdBy: 'u1',
  updatedAt: startsAt,
);

MonthSummary _summary() => MonthSummary(
  month: DateTime(2026, 3),
  spend: 12450,
  income: 0,
  expenseCount: 2,
);

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime.utc(2026));
  });

  late _MockWatchLists watchLists;
  late _MockWatchSummary watchSummary;
  late _MockWatchUpcoming watchUpcoming;
  late _MockWatchPinned watchPinned;
  late _MockWatchActivity watchActivity;
  late AppDatabase db;
  late CurrentPartnership current;
  late StreamController<List<ShoppingList>> listsController;
  late StreamController<MonthSummary> summaryController;
  late StreamController<List<Event>> upcomingController;
  late StreamController<List<Event>> pinnedController;
  final DateTime now = DateTime.utc(2026, 3, 15);

  HomeCubit buildCubit() => HomeCubit(
    watchLists,
    watchSummary,
    watchUpcoming,
    watchPinned,
    watchActivity,
    FixedClock(now),
    current,
    db,
  );

  setUp(() {
    watchLists = _MockWatchLists();
    watchSummary = _MockWatchSummary();
    watchUpcoming = _MockWatchUpcoming();
    watchPinned = _MockWatchPinned();
    watchActivity = _MockWatchActivity();
    when(() => watchActivity()).thenAnswer(
      (_) => Stream<List<PartnerActivity>>.value(const <PartnerActivity>[]),
    );
    db = AppDatabase.forTesting();
    current = CurrentPartnership()
      ..set(
        partnershipId: 'p1',
        userId: 'u1',
        partnerId: 'u2',
        currency: 'EUR',
        user1Id: 'u1',
      );
    listsController = StreamController<List<ShoppingList>>.broadcast();
    summaryController = StreamController<MonthSummary>.broadcast();
    upcomingController = StreamController<List<Event>>.broadcast();
    pinnedController = StreamController<List<Event>>.broadcast();

    when(() => watchLists()).thenAnswer((_) => listsController.stream);
    when(() => watchSummary(any()))
        .thenAnswer((_) => summaryController.stream);
    when(() => watchUpcoming(any()))
        .thenAnswer((_) => upcomingController.stream);
    when(() => watchPinned()).thenAnswer((_) => pinnedController.stream);
  });

  tearDown(() async {
    await listsController.close();
    await summaryController.close();
    await upcomingController.close();
    await pinnedController.close();
    await db.close();
  });

  void emitAll({
    List<ShoppingList> lists = const [],
    MonthSummary? summary,
    List<Event> upcoming = const [],
    List<Event> pinned = const [],
  }) {
    listsController.add(lists);
    summaryController.add(summary ?? _summary());
    upcomingController.add(upcoming);
    pinnedController.add(pinned);
  }

  blocTest<HomeCubit, HomeState>(
    'ranks active lists by open count desc, then updatedAt desc, keeping '
    'only the top 3',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll(
        lists: [
          _list('a', openCount: 1, updatedAt: DateTime.utc(2026, 3, 10)),
          _list('b', openCount: 5, updatedAt: DateTime.utc(2026, 3, 1)),
          _list('c', openCount: 5, updatedAt: DateTime.utc(2026, 3, 5)),
          _list('d', openCount: 0, updatedAt: DateTime.utc(2026, 3, 20)),
        ],
      );
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.activeLists.map((ShoppingList l) => l.id).toList(), [
        'c',
        'b',
        'a',
      ]);
    },
  );

  blocTest<HomeCubit, HomeState>(
    'puts the partner activity stream into the loaded data',
    build: () {
      when(() => watchActivity()).thenAnswer(
        (_) => Stream.value([
          PartnerActivity(
            kind: PartnerActivityKind.eventAdded,
            targetId: 'e1',
            at: DateTime.utc(2026, 3, 14),
            eventTitle: 'Dinner',
          ),
        ]),
      );
      return buildCubit();
    },
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll();
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.activity.single.targetId, 'e1');
    },
  );

  blocTest<HomeCubit, HomeState>(
    'keeps only the next 3 upcoming events',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll(
        upcoming: [
          _event('e1', startsAt: now.add(const Duration(days: 1))),
          _event('e2', startsAt: now.add(const Duration(days: 2))),
          _event('e3', startsAt: now.add(const Duration(days: 3))),
          _event('e4', startsAt: now.add(const Duration(days: 4))),
        ],
      );
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.upcoming.map((Event e) => e.id).toList(), [
        'e1',
        'e2',
        'e3',
      ]);
    },
  );

  blocTest<HomeCubit, HomeState>(
    'countdown is the earliest upcoming pinned event, ignoring a past one',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll(
        pinned: [
          _event(
            'past',
            startsAt: now.subtract(const Duration(days: 1)),
            isPinned: true,
          ),
          _event(
            'soon',
            startsAt: now.add(const Duration(days: 2)),
            isPinned: true,
          ),
          _event(
            'later',
            startsAt: now.add(const Duration(days: 10)),
            isPinned: true,
          ),
        ],
      );
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.countdown?.id, 'soon');
    },
  );

  blocTest<HomeCubit, HomeState>(
    'countdown and upcoming use the next occurrence of a repeating event',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      // Weekly series that started two weeks before `now`.
      final Event weekly = _event(
        'weekly',
        startsAt: DateTime(2026, 3, 1, 12),
        isPinned: true,
        repeatRule: RepeatRule.weekly,
      );
      emitAll(
        pinned: [weekly],
        upcoming: [
          weekly,
          _event('one-off', startsAt: now.add(const Duration(days: 20))),
        ],
      );
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      final DateTime c = state.data.countdown!.startsAt;
      expect(c, DateTime(2026, 3, 15, 12));
      expect(state.data.upcoming.map((Event e) => e.id).toList(), [
        'weekly',
        'one-off',
      ]);
      expect(state.data.upcoming.first.startsAt, DateTime(2026, 3, 15, 12));
    },
  );

  blocTest<HomeCubit, HomeState>(
    'countdown moves to the following occurrence once one has passed',
    build: () => HomeCubit(
      watchLists,
      watchSummary,
      watchUpcoming,
      watchPinned,
        watchActivity,
      FixedClock(DateTime(2026, 3, 15, 13)),
      current,
      db,
    ),
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll(
        pinned: [
          _event(
            'weekly',
            startsAt: DateTime(2026, 3, 1, 12),
            isPinned: true,
            repeatRule: RepeatRule.weekly,
          ),
        ],
      );
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.countdown!.startsAt, DateTime(2026, 3, 22, 12));
    },
  );

  blocTest<HomeCubit, HomeState>(
    'no pinned events means no countdown',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll();
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.countdown, isNull);
    },
  );

  blocTest<HomeCubit, HomeState>(
    'passes this month\'s spend summary through unchanged',
    build: buildCubit,
    act: (HomeCubit cubit) {
      cubit.start();
      emitAll(summary: _summary());
    },
    verify: (HomeCubit cubit) {
      final HomeLoaded state = cubit.state as HomeLoaded;
      expect(state.data.monthSpend, _summary());
      verify(() => watchSummary(DateTime(2026, 3))).called(1);
    },
  );

  test('shows the partner name once their profile is mirrored after Home '
      'started (right after pairing)', () async {
    final HomeCubit cubit = buildCubit()..start();
    listsController.add(const <ShoppingList>[]);
    summaryController.add(_summary());
    upcomingController.add(const <Event>[]);
    pinnedController.add(const <Event>[]);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((cubit.state as HomeLoaded).data.partnerName, '');

    await db.partnershipDao.applyRemoteProfile(
      ProfileRow(
        userId: 'u2',
        displayName: 'Ana Horvat',
        avatarUrl: null,
        currentPartnershipId: 'p1',
        updatedAt: now,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect((cubit.state as HomeLoaded).data.partnerName, 'Ana Horvat');
    await cubit.close();
  });

  test('refreshMonth follows the calendar into a new month (app resumed '
      'after the 1st)', () async {
    final _MutableClock clock = _MutableClock(DateTime(2026, 3, 31, 22));
    final HomeCubit cubit = HomeCubit(
      watchLists,
      watchSummary,
      watchUpcoming,
      watchPinned,
      watchActivity,
      clock,
      current,
      db,
    )..start();
    addTearDown(cubit.close);
    verify(() => watchSummary(DateTime(2026, 3))).called(1);

    cubit.refreshMonth();
    verifyNever(() => watchSummary(any()));

    clock.value = DateTime(2026, 4, 1, 8);
    cubit.refreshMonth();
    verify(() => watchSummary(DateTime(2026, 4))).called(1);
  });
}

class _MutableClock implements Clock {
  _MutableClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}
