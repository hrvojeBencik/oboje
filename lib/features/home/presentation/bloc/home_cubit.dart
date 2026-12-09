import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/combine_latest.dart';
import '../../../calendar/domain/entities/event.dart';
import '../../../calendar/domain/event_occurrences.dart';
import '../../../calendar/domain/usecases/watch_pinned_events_use_case.dart';
import '../../../calendar/domain/usecases/watch_upcoming_events_use_case.dart';
import '../../../finance/domain/entities/month_summary.dart';
import '../../../finance/domain/usecases/watch_month_summary_use_case.dart';
import '../../../lists/domain/entities/shopping_list.dart';
import '../../../lists/domain/usecases/watch_lists_use_case.dart';
import '../../domain/home_data.dart';
import '../../domain/partner_activity.dart';
import '../../domain/usecases/watch_partner_activity_use_case.dart';
import 'home_state.dart';
import '../../../../core/util/first_name.dart';

typedef _HomeStreams = ({
  List<ShoppingList> lists,
  MonthSummary monthSpend,
  List<Event> upcoming,
  List<Event> pinned,
});

/// Drives `HomeScreen`: composes the live lists / month-summary / events
/// streams (`ListsRepository`, `FinanceRepository`, `EventsRepository`)
/// via `combineLatest4` with live partner/my-profile rows
/// (`PartnershipDao.watchProfile`) into a single [HomeData] snapshot. The
/// profiles are watched, not read once: right after pairing the partner's
/// row is still on its way into Drift (`SessionCubit` mirrors it), and a
/// one-shot read showed "Former partner" until the next app start.
@injectable
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(
    this._watchLists,
    this._watchMonthSummary,
    this._watchUpcoming,
    this._watchPinned,
    this._watchActivity,
    this._clock,
    this._current,
    this._db,
  ) : super(const HomeState.loading());

  final WatchListsUseCase _watchLists;
  final WatchMonthSummaryUseCase _watchMonthSummary;
  final WatchUpcomingEventsUseCase _watchUpcoming;
  final WatchPinnedEventsUseCase _watchPinned;
  final WatchPartnerActivityUseCase _watchActivity;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;

  StreamSubscription<_HomeStreams>? _subscription;
  StreamSubscription<List<PartnerActivity>>? _activitySubscription;
  StreamSubscription<ProfileRow?>? _myProfileSubscription;
  StreamSubscription<ProfileRow?>? _partnerProfileSubscription;
  List<PartnerActivity> _activity = const <PartnerActivity>[];
  _HomeStreams? _lastStreams;
  String? _myName;
  String? _partnerName;
  DateTime? _partnerLastActive;
  DateTime? _startedMonth;

  /// Subscribes to the live streams for the current month/"now" and the
  /// two profile rows. Safe to call again; the previous subscriptions are
  /// cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    unawaited(_activitySubscription?.cancel());
    final DateTime now = _clock.now().toLocal();
    _startedMonth = DateTime(now.year, now.month);
    _subscription =
        combineLatest4(
          _watchLists(),
          _watchMonthSummary(DateTime(now.year, now.month)),
          _watchUpcoming(DateTime(now.year, now.month, now.day)),
          _watchPinned(),
          (
            List<ShoppingList> lists,
            MonthSummary monthSpend,
            List<Event> upcoming,
            List<Event> pinned,
          ) => (
            lists: lists,
            monthSpend: monthSpend,
            upcoming: upcoming,
            pinned: pinned,
          ),
        ).listen((_HomeStreams streams) {
          _lastStreams = streams;
          _emitBuilt();
        });
    _activitySubscription = _watchActivity().listen((
      List<PartnerActivity> activity,
    ) {
      _activity = activity;
      _emitBuilt();
    });
    _current.currencyListenable.removeListener(_emitBuilt);
    _current.currencyListenable.addListener(_emitBuilt);
    _watchProfiles();
  }

  /// Restarts the live streams when the calendar month changed since
  /// [start] (the app came back after the 1st), so the hero shows the new
  /// month's spend. `HomeScreen` calls this on app resume.
  void refreshMonth() {
    final DateTime? started = _startedMonth;
    if (started == null || isClosed) return;
    final DateTime now = _clock.now().toLocal();
    if (DateTime(now.year, now.month) == started) return;
    start();
  }

  void _watchProfiles() {
    unawaited(_myProfileSubscription?.cancel());
    unawaited(_partnerProfileSubscription?.cancel());
    _myProfileSubscription = null;
    _partnerProfileSubscription = null;
    final String? myId = _current.userId;
    final String? partnerId = _current.partnerId;
    if (myId != null) {
      _myProfileSubscription = _db.partnershipDao.watchProfile(myId).listen((
        ProfileRow? mine,
      ) {
        if (mine?.displayName == _myName) return;
        _myName = mine?.displayName;
        _emitBuilt();
      });
    }
    if (partnerId != null) {
      _partnerProfileSubscription = _db.partnershipDao
          .watchProfile(partnerId)
          .listen((ProfileRow? partner) {
            if (partner?.displayName == _partnerName &&
                partner?.updatedAt == _partnerLastActive) {
              return;
            }
            _partnerName = partner?.displayName;
            _partnerLastActive = partner?.updatedAt;
            _emitBuilt();
          });
    }
  }

  void _emitBuilt() {
    final _HomeStreams? streams = _lastStreams;
    if (streams == null) return;

    final List<ShoppingList> sortedLists = [...streams.lists]
      ..sort((ShoppingList a, ShoppingList b) {
        final int byOpen = b.openCount.compareTo(a.openCount);
        if (byOpen != 0) return byOpen;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    final DateTime now = _clock.now().toLocal();
    // A repeating event counts as its next occurrence at or after now,
    // re-timed so the UI shows that date; one-offs are unchanged.
    final List<Event> pinnedNext = _nextEvents(streams.pinned, now);
    final Event? countdown = pinnedNext.isEmpty ? null : pinnedNext.first;
    final List<Event> upcomingNext = _nextEvents(streams.upcoming, now);

    final String myName = _myName ?? '';
    final String partnerName = _partnerName ?? '';

    emit(
      HomeState.loaded(
        HomeData(
          partnerName: partnerName,
          partnerInitial: nameInitial(partnerName),
          myName: myName,
          myInitial: nameInitial(myName),
          partnerLastActive: _partnerLastActive,
          countdown: countdown,
          activeLists: sortedLists.take(3).toList(),
          monthSpend: streams.monthSpend,
          upcoming: upcomingNext.take(3).toList(),
          currency: _current.currency ?? 'EUR',
          activity: _activity,
        ),
      ),
    );
  }

  /// Each event's next occurrence at or after [now], soonest first; events
  /// with none left are dropped.
  List<Event> _nextEvents(List<Event> events, DateTime now) {
    final List<Event> next = <Event>[
      for (final Event event in events)
        if (nextOccurrence(event, now) case final EventOccurrence o)
          o.toEvent(),
    ];
    next.sort((Event a, Event b) => a.startsAt.compareTo(b.startsAt));
    return next;
  }

  @override
  Future<void> close() async {
    _current.currencyListenable.removeListener(_emitBuilt);
    await _subscription?.cancel();
    await _activitySubscription?.cancel();
    await _myProfileSubscription?.cancel();
    await _partnerProfileSubscription?.cancel();
    return super.close();
  }
}
