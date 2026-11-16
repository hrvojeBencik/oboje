import 'package:drift/drift.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart'
    show CategoryKind, Frequency, Payer, TransactionType;
import '../../../../core/db/date_only.dart';
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/ids.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/month_summary.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/finance_failure.dart';
import '../../domain/materialize_recurring.dart';
import '../../domain/repositories/finance_repository.dart';
import '../combine_latest.dart';
import '../finance_dao_x.dart';
import '../mappers/finance_mappers.dart';

part 'drift_finance_repository_transactions.dart';
part 'drift_finance_repository_recurring.dart';

/// [FinanceRepository] backed by Drift via [AppDatabase.financeDao] and
/// [AppDatabase.recurringRulesDao]. Split across this file (categories,
/// funds, month summary) and two `part`s to stay within the line budget:
/// [_TransactionsMixin] (transactions) and [_RecurringMixin] (recurring
/// rules + materialization). Read-before-write helpers: `FinanceDaoX`
/// (../finance_dao_x.dart); row ↔ entity mapping: `../mappers/finance_mappers.dart`.
@LazySingleton(as: FinanceRepository)
class DriftFinanceRepository
    with _TransactionsMixin, _RecurringMixin
    implements FinanceRepository {
  DriftFinanceRepository(this._db, this._current, this._clock);

  @override
  final AppDatabase _db;
  @override
  final CurrentPartnership _current;
  @override
  final Clock _clock;

  // -- Categories ------------------------------------------------------

  @override
  Stream<List<Category>> watchCategories() {
    final partnershipId = _current.requirePartnershipId();
    return _db.financeDao
        .watchCategories(partnershipId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  @override
  Future<Category> addCategory({
    required String name,
    required String icon,
    required String color,
    required CategoryKind kind,
  }) async {
    final partnershipId = _current.requirePartnershipId();
    final now = _clock.now();
    final id = newId();
    await _db.financeDao.upsertCategory(
      CategoriesCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        name: name,
        icon: icon,
        color: color,
        kind: kind,
      ),
    );
    return (await _db.financeDao.getCategory(id))!.toEntity();
  }

  @override
  Future<void> renameCategory(String categoryId, String name) async {
    final row = await _db.financeDao.requireCategory(categoryId);
    final updated = row.copyWith(name: name, updatedAt: _clock.now());
    await _db.financeDao.upsertCategory(updated.toCompanion(false));
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final inUse = await _db.financeDao.countTransactionsForCategory(categoryId);
    final inRule = await _db.recurringRulesDao.countRulesForCategory(
      categoryId,
    );
    if (inUse > 0 || inRule > 0) throw const FinanceFailure('category_in_use');
    await _db.financeDao.softDeleteCategory(categoryId, _clock.now());
  }

  // -- Funds -------------------------------------------------------------

  @override
  Stream<List<Fund>> watchFunds() {
    final partnershipId = _current.requirePartnershipId();
    return combineLatest(
      _db.financeDao.watchFunds(partnershipId),
      _db.financeDao.watchFundBalances(partnershipId),
      (rows, balances) => [
        for (final row in rows) row.toEntity(balances[row.id]),
      ],
    );
  }

  @override
  Stream<Fund?> watchFund(String fundId) {
    final partnershipId = _current.requirePartnershipId();
    return combineLatest(
      _db.financeDao.watchFund(fundId),
      _db.financeDao.watchFundBalances(partnershipId),
      (row, balances) => row?.toEntity(balances[row.id]),
    );
  }

  @override
  Future<Fund> createFund({
    required String name,
    required String icon,
    int? targetAmount,
    DateTime? deadline,
  }) async {
    final partnershipId = _current.requirePartnershipId();
    final now = _clock.now();
    final id = newId();
    await _db.financeDao.upsertFund(
      FundsCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        name: name,
        icon: icon,
        targetAmount: Value(targetAmount),
        deadline: Value(deadline == null ? null : dateOnly(deadline)),
      ),
    );
    return (await _db.financeDao.getFund(id))!.toEntity();
  }

  @override
  Future<void> updateFund(
    String fundId, {
    String? name,
    String? icon,
    int? targetAmount,
    bool clearTargetAmount = false,
    DateTime? deadline,
    bool clearDeadline = false,
  }) async {
    final row = await _db.financeDao.requireFund(fundId);
    final updated = row.copyWith(
      name: name ?? row.name,
      icon: icon ?? row.icon,
      targetAmount: clearTargetAmount
          ? const Value(null)
          : optionalValue(targetAmount),
      deadline: clearDeadline
          ? const Value(null)
          : optionalValue(deadline == null ? null : dateOnly(deadline)),
      updatedAt: _clock.now(),
    );
    await _db.financeDao.upsertFund(updated.toCompanion(false));
  }

  @override
  Future<void> deleteFund(String fundId) async {
    final balance = await _db.financeDao.fundBalance(fundId);
    if (balance != 0) throw const FinanceFailure('fund_not_empty');
    final inRule = await _db.recurringRulesDao.countRulesForFund(fundId);
    if (inRule > 0) throw const FinanceFailure('fund_in_use');
    await _db.financeDao.softDeleteFund(fundId, _clock.now());
  }

  // -- Month summary -------------------------------------------------------

  @override
  Stream<MonthSummary> watchMonthSummary(DateTime month) {
    final partnershipId = _current.requirePartnershipId();
    // Half-open [first of month, first of next month) in local time, the
    // same convention date-only values are stored with (see date_only.dart).
    // Ending at 00:00 on the last day dropped that whole day.
    final start = DateTime(month.year, month.month);
    final end = DateTime(month.year, month.month + 1);
    return _db.financeDao
        .watchTransactions(partnershipId, from: start, toExclusive: end)
        .map((rows) => _summarize(rows, start, _current.isUser1));
  }

  /// [rows] already come from `watchTransactions`, scoped to the month.
  /// `settlement` rows are excluded from [MonthSummary.spend]/`income`
  /// (they're a transfer, not spend) but still move the balance: a
  /// settlement paid by the debtor closes the gap it was created for, so
  /// it must shift `diff` by twice its amount, same as the old (buggy)
  /// approach of recording it as an `expense` did — except now that
  /// shift comes from its own term instead of inflating `spend`. A
  /// settlement paid by user1 pushes `diff` up (towards user1 being owed
  /// more / owing less); paid by user2 it pushes `diff` down — the
  /// opposite of an `expense`, because paying a settlement discharges
  /// debt rather than creating it.
  static MonthSummary _summarize(
    List<TransactionRow> rows,
    DateTime month,
    bool isUser1,
  ) {
    var spend = 0;
    var income = 0;
    var user1 = 0;
    var user2 = 0;
    var settlementUser1 = 0;
    var settlementUser2 = 0;
    for (final row in rows) {
      switch (row.type) {
        case TransactionType.expense:
          spend += row.amount;
          switch (row.paidBy) {
            case Payer.user1:
              user1 += row.amount;
            case Payer.user2:
              user2 += row.amount;
            case Payer.shared:
              break;
          }
        case TransactionType.income:
          income += row.amount;
        case TransactionType.settlement:
          switch (row.paidBy) {
            case Payer.user1:
              settlementUser1 += row.amount;
            case Payer.user2:
              settlementUser2 += row.amount;
            case Payer.shared:
              break;
          }
        case TransactionType.fundDeposit:
        case TransactionType.fundWithdrawal:
          break;
      }
    }
    final diff = user1 - user2 + 2 * settlementUser1 - 2 * settlementUser2;
    final rawDifference = isUser1 ? diff : -diff;
    final settleUp = rawDifference ~/ 2;
    return MonthSummary(
      month: month,
      spend: spend,
      income: income,
      settleUp: settleUp,
      rawDifference: rawDifference,
    );
  }
}
