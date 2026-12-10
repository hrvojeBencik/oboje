import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/converters.dart' show TransactionType;
import '../../../core/session/current_partnership.dart';
import '../../../core/util/first_name.dart';
import '../../calendar/data/mappers/event_mappers.dart';
import '../../calendar/domain/event_occurrences.dart';
import '../../finance/data/mappers/finance_mappers.dart';
import '../../finance/domain/monthly_budget.dart'
    show excludedSpendingCategoryIds;
import '../domain/month_recap.dart';
import '../domain/recap_builder.dart';
import '../domain/recap_repository.dart';

/// [RecapRepository] over the local Drift tables: a handful of one-shot
/// queries for the month, handed to `buildMonthRecap`.
@LazySingleton(as: RecapRepository)
class DriftRecapRepository implements RecapRepository {
  DriftRecapRepository(this._db, this._current);

  final AppDatabase _db;
  final CurrentPartnership _current;

  @override
  Future<MonthRecap?> load(DateTime month) async {
    final String? pid = _current.partnershipId;
    final String? me = _current.userId;
    if (pid == null || me == null) return null;
    final DateTime start = DateTime(month.year, month.month);
    final DateTime end = DateTime(month.year, month.month + 1);
    final DateTime previousStart = DateTime(month.year, month.month - 1);
    final bool solo = _current.partnerId == null;

    final List<TransactionRow> transactions = await (_db.select(
      _db.transactions,
    )..where((t) => t.partnershipId.equals(pid) & t.deletedAt.isNull())).get();
    final List<CategoryRow> categoryRows =
        await (_db.select(_db.categories)..where(
              (t) => t.partnershipId.equals(pid) & t.deletedAt.isNull(),
            ))
            .get();
    final Map<String, String> categories = {
      for (final CategoryRow c in categoryRows) c.id: c.name,
    };
    final Set<String> excludedCategories = excludedSpendingCategoryIds(
      categoryRows.map((CategoryRow c) => c.toEntity()),
    );

    final RecapInput input = RecapInput(
      month: start,
      myId: me,
      solo: solo,
      eventDays: await _eventDays(pid, me, start, end),
      ticks: await _ticks(pid, start, end),
      listsCompleted: await _listsCompleted(pid, start, end),
      expenses: [
        for (final TransactionRow t in transactions)
          if (t.type == TransactionType.expense &&
              !excludedCategories.contains(t.categoryId) &&
              _within(t.occurredOn.toLocal(), start, end))
            RecapExpense(
              at: t.occurredOn.toLocal(),
              amount: t.amount,
              categoryName: categories[t.categoryId],
            ),
      ],
      previousSpend: transactions
          .where(
            (t) =>
                t.type == TransactionType.expense &&
                !excludedCategories.contains(t.categoryId) &&
                _within(t.occurredOn.toLocal(), previousStart, start),
          )
          .fold(0, (int s, t) => s + t.amount),
      goals: await _goals(pid, transactions, start, end),
      thanks: [
        for (final ThanksRow t in await _db.thanksDao.thanksBetween(
          pid,
          start,
          end,
        ))
          RecapThankInput(fromMe: t.createdBy == me, at: t.createdAt),
      ],
    );

    final ProfileRow? mine = await _db.partnershipDao.watchProfile(me).first;
    final String? partnerId = _current.partnerId;
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.watchProfile(partnerId).first;
    return buildMonthRecap(input).withNames(
      me: firstName(mine?.displayName),
      partner: firstName(partner?.displayName),
    );
  }

  static bool _within(DateTime at, DateTime start, DateTime end) =>
      !at.isBefore(start) && at.isBefore(end);

  /// The day of every occurrence in the month of the events the couple had
  /// (a partner's "just me" event is not theirs together).
  Future<List<DateTime>> _eventDays(
    String pid,
    String me,
    DateTime start,
    DateTime end,
  ) async {
    final List<EventRow> rows = await _db.eventsDao.watchAll(pid).first;
    return [
      for (final EventRow r in rows)
        if (!r.isPersonal || r.createdBy == me)
          for (final EventOccurrence o in occurrencesInRange(
            r.toEntity(),
            start,
            end,
          ))
            if (_within(o.start.toLocal(), start, end)) o.start.toLocal(),
    ];
  }

  Future<List<RecapTick>> _ticks(
    String pid,
    DateTime start,
    DateTime end,
  ) async {
    final Map<String, String> lists = {
      for (final ListRow l
          in await (_db.select(_db.lists)..where(
                (t) => t.partnershipId.equals(pid) & t.deletedAt.isNull(),
              ))
              .get())
        l.id: l.name,
    };
    final List<ListItemRow> items =
        await (_db.select(_db.listItems)..where(
              (t) =>
                  t.partnershipId.equals(pid) &
                  t.deletedAt.isNull() &
                  t.isChecked.equals(true) &
                  t.checkedAt.isBiggerOrEqualValue(start) &
                  t.checkedAt.isSmallerThanValue(end),
            ))
            .get();
    return [
      for (final ListItemRow i in items)
        if (lists[i.listId] case final String name)
          RecapTick(
            listId: i.listId,
            listName: name,
            by: i.checkedBy,
            at: i.checkedAt!,
          ),
    ];
  }

  /// Lists that have items, all ticked, the last of them ticked this month.
  Future<int> _listsCompleted(String pid, DateTime start, DateTime end) async {
    final List<ListItemRow> items = await (_db.select(
      _db.listItems,
    )..where((t) => t.partnershipId.equals(pid) & t.deletedAt.isNull())).get();
    final Set<String> liveLists = {
      for (final ListRow l
          in await (_db.select(_db.lists)..where(
                (t) => t.partnershipId.equals(pid) & t.deletedAt.isNull(),
              ))
              .get())
        l.id,
    };
    final Map<String, List<ListItemRow>> byList = {};
    for (final ListItemRow i in items) {
      if (liveLists.contains(i.listId)) {
        (byList[i.listId] ??= <ListItemRow>[]).add(i);
      }
    }
    int completed = 0;
    for (final List<ListItemRow> list in byList.values) {
      if (!list.every((i) => i.isChecked && i.checkedAt != null)) continue;
      final DateTime last = list
          .map((i) => i.checkedAt!)
          .reduce((a, b) => a.isAfter(b) ? a : b);
      if (_within(last.toLocal(), start, end)) completed++;
    }
    return completed;
  }

  Future<List<RecapGoalInput>> _goals(
    String pid,
    List<TransactionRow> transactions,
    DateTime start,
    DateTime end,
  ) async {
    final List<FundRow> funds = await (_db.select(
      _db.funds,
    )..where((t) => t.partnershipId.equals(pid) & t.deletedAt.isNull())).get();
    int signed(TransactionRow t) => switch (t.type) {
      TransactionType.fundDeposit => t.amount,
      TransactionType.fundWithdrawal => -t.amount,
      _ => 0,
    };
    return [
      for (final FundRow f in funds)
        if ((f.targetAmount ?? 0) > 0)
          () {
            final List<TransactionRow> own = transactions
                .where((t) => t.fundId == f.id)
                .toList();
            int sum(bool Function(DateTime) test) => own
                .where((t) => test(t.occurredOn.toLocal()))
                .fold(0, (int s, t) => s + signed(t));
            return RecapGoalInput(
              name: f.name,
              icon: f.icon,
              target: f.targetAmount!,
              balanceAtStart: sum((d) => d.isBefore(start)),
              balanceAtEnd: sum((d) => d.isBefore(end)),
              depositedInMonth: sum((d) => _within(d, start, end)),
            );
          }(),
    ];
  }
}
