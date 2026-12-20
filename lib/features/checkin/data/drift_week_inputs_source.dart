import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../../core/session/current_partnership.dart';
import '../../../core/util/first_name.dart';
import '../../calendar/domain/repositories/events_repository.dart';
import '../../finance/domain/repositories/finance_repository.dart';
import '../domain/checkin_week.dart';
import '../domain/week_inputs_source.dart';
import '../domain/week_summary.dart';

/// [WeekInputsSource] over the local database and repositories: one read of
/// each source (events, month's transactions, categories, funds, recurring
/// rules, list items). Nothing is fetched from the server.
@LazySingleton(as: WeekInputsSource)
class DriftWeekInputsSource implements WeekInputsSource {
  DriftWeekInputsSource(this._db, this._current, this._events, this._finance);

  final AppDatabase _db;
  final CurrentPartnership _current;
  final EventsRepository _events;
  final FinanceRepository _finance;

  @override
  Future<WeekInputs> load(DateTime now) async {
    final String partnershipId = _current.requirePartnershipId();
    final CheckinWeek week = CheckinWeek.reviewing(now);
    final DateTime local = now.toLocal();
    final DateTime monthStart = DateTime(local.year, local.month);
    final DateTime from = monthStart.isBefore(week.start)
        ? monthStart
        : week.start;

    final String? myId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? me = myId == null
        ? null
        : await _db.partnershipDao.getProfile(myId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    return WeekInputs(
      events: await _events.watchAll().first,
      transactions: await _finance.watchTransactions(from: from).first,
      categories: await _finance.watchCategories().first,
      funds: await _finance.watchFunds().first,
      rules: await _finance.watchRules().first,
      items: await _items(partnershipId),
      myUserId: myId,
      partnerUserId: partnerId,
      myName: firstName(me?.displayName),
      partnerName: firstName(partner?.displayName),
      monthlyLimit: _current.monthlyBudgetCents,
      currency: _current.currency ?? 'EUR',
    );
  }

  /// Live items of live lists, reduced to what the check-in reads.
  Future<List<CheckinItem>> _items(String partnershipId) async {
    final query =
        _db.select(_db.listItems).join([
          innerJoin(_db.lists, _db.lists.id.equalsExp(_db.listItems.listId)),
        ])..where(
          _db.listItems.partnershipId.equals(partnershipId) &
              _db.listItems.deletedAt.isNull() &
              _db.lists.deletedAt.isNull(),
        );
    final rows = await query.get();
    return <CheckinItem>[
      for (final row in rows)
        () {
          final ListItemRow item = row.readTable(_db.listItems);
          return CheckinItem(
            text: item.itemText,
            createdBy: item.createdBy,
            createdAt: item.createdAt,
            isChecked: item.isChecked,
            checkedAt: item.checkedAt,
            checkedBy: item.checkedBy,
            dueDate: item.dueDate,
          );
        }(),
    ];
  }
}
