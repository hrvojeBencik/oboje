import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show AttachmentParent, Payer;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../data/combine_latest.dart';
import '../../domain/balance.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/month_summary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/transaction_day_group.dart';
import '../../domain/usecases/delete_transaction_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/settle_up_use_case.dart';
import '../../domain/usecases/watch_month_summary_use_case.dart';
import '../../domain/usecases/watch_running_balance_use_case.dart';
import '../../domain/usecases/watch_transactions_use_case.dart';
import 'finance_state.dart';
import '../../../../core/util/first_name.dart';

typedef _SummaryAndTxns = ({MonthSummary summary, List<Transaction> txns});
typedef _WithCategories = ({
  MonthSummary summary,
  List<Transaction> txns,
  List<Category> categories,
});
typedef _AllData = ({
  MonthSummary summary,
  List<Transaction> txns,
  List<Category> categories,
  List<Fund> funds,
  RunningBalance balance,
});

/// Drives `FinanceScreen`: the live month summary/transactions/categories/
/// funds streams, the running balance (all months, see `balance.dart`),
/// segment + category/payer filters, month navigation, delete-with-undo
/// (pattern from `ListsCubit`,
/// ../../../lists/presentation/bloc/lists_cubit.dart) and settle-up, which
/// `SettleUpUseCase` records as one `settlement` for the whole running
/// balance. A `settlement` is a transfer, not spend: it is excluded from
/// `MonthSummary.spend`.
@injectable
class FinanceCubit extends Cubit<FinanceState> {
  FinanceCubit(
    this._watchMonthSummary,
    this._watchTransactions,
    this._watchCategories,
    this._watchFunds,
    this._watchBalance,
    this._deleteTransaction,
    this._settleUp,
    this._clock,
    this._current,
    this._db,
  ) : super(const FinanceState.loading());

  final WatchMonthSummaryUseCase _watchMonthSummary;
  final WatchTransactionsUseCase _watchTransactions;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;
  final WatchRunningBalanceUseCase _watchBalance;
  final DeleteTransactionUseCase _deleteTransaction;
  final SettleUpUseCase _settleUp;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;

  /// Delay before a pending delete is actually sent to the repository.
  /// See `ListsCubit.undoDelay` for why this is mutable.
  static Duration undoDelay = const Duration(seconds: 8);

  StreamSubscription<_AllData>? _subscription;
  StreamSubscription<Set<String>>? _receiptsSubscription;
  StreamSubscription<ProfileRow?>? _myProfileSubscription;
  StreamSubscription<ProfileRow?>? _partnerProfileSubscription;
  Set<String> _receiptIds = const <String>{};
  DateTime _month = DateTime(0);
  FinanceSegment _segment = FinanceSegment.transactions;
  String? _categoryFilter;
  Payer? _payerFilter;
  _AllData? _lastData;
  String? _myName;
  String? _partnerName;
  Timer? _undoTimer;
  Transaction? _pendingDelete;

  /// Subscribes to the live streams for the current month/filters. Safe to
  /// call again; the previous subscription is cancelled first.
  void start() {
    _month = _monthStart(_clock.now());
    _resubscribe();
    unawaited(_receiptsSubscription?.cancel());
    final String? partnershipId = _current.partnershipId;
    if (partnershipId != null) {
      _receiptsSubscription = _db.attachmentsDao
          .watchParentIdsWithAttachments(
            AttachmentParent.transaction,
            partnershipId,
          )
          .listen((Set<String> ids) {
            _receiptIds = ids;
            _emitBuilt();
          });
    }
    _watchNames();
  }

  void setSegment(FinanceSegment segment) {
    _segment = segment;
    _emitBuilt();
  }

  void setCategoryFilter(String? categoryId) {
    _categoryFilter = categoryId;
    _resubscribe();
  }

  void setPayerFilter(Payer? payer) {
    _payerFilter = payer;
    _resubscribe();
  }

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    _resubscribe();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    _resubscribe();
  }

  /// Removes the transaction with [id] from view immediately and
  /// schedules its repository deletion after [undoDelay] unless
  /// [undoDelete] cancels it first, mirroring `ListsCubit.deleteList`.
  void deleteTransaction(String id) {
    final _AllData? data = _lastData;
    if (data == null) return;
    Transaction? target;
    for (final Transaction t in data.txns) {
      if (t.id == id) target = t;
    }
    if (target == null) return;
    unawaited(_flushPendingDelete());
    _pendingDelete = target;
    _emitBuilt();
    _undoTimer = Timer(undoDelay, () {
      _pendingDelete = null;
      unawaited(_deleteTransaction(id));
    });
  }

  void undoDelete() {
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    _emitBuilt();
  }

  /// Records one settlement for the whole running balance, dated today
  /// (see `SettleUpUseCase`). A no-op while the balance is zero. [note] is
  /// the transaction note (callers pass the localized `settleUpNote`,
  /// since a `Cubit` has no `AppLocalizations` of its own).
  Future<void> settleUp({String? note}) async {
    await _settleUp(note: note);
  }

  void _resubscribe() {
    unawaited(_subscription?.cancel());
    final DateTime from = _month;
    final DateTime to = DateTime(
      _month.year,
      _month.month + 1,
    ).subtract(const Duration(milliseconds: 1));
    final Stream<_SummaryAndTxns> summaryAndTxns = combineLatest(
      _watchMonthSummary(_month),
      _watchTransactions(
        from: from,
        to: to,
        categoryId: _categoryFilter,
        paidBy: _payerFilter,
      ),
      (MonthSummary summary, List<Transaction> txns) =>
          (summary: summary, txns: txns),
    );
    final Stream<_WithCategories> withCategories = combineLatest(
      summaryAndTxns,
      _watchCategories(),
      (_SummaryAndTxns st, List<Category> categories) =>
          (summary: st.summary, txns: st.txns, categories: categories),
    );
    _subscription =
        combineLatest(
          withCategories,
          combineLatest(
            _watchFunds(),
            _watchBalance(),
            (List<Fund> funds, RunningBalance balance) =>
                (funds: funds, balance: balance),
          ),
          (
            _WithCategories wc,
            ({List<Fund> funds, RunningBalance balance}) fb,
          ) => (
            summary: wc.summary,
            txns: wc.txns,
            categories: wc.categories,
            funds: fb.funds,
            balance: fb.balance,
          ),
        ).listen(
          (_AllData data) {
            _lastData = data;
            _emitBuilt();
          },
          onError: (Object _, StackTrace _) => emit(const FinanceState.error()),
        );
  }

  void _emitBuilt() {
    final _AllData? data = _lastData;
    if (data == null) return;
    final Transaction? pending = _pendingDelete;
    final List<Transaction> visible = pending == null
        ? data.txns
        : [
            for (final Transaction t in data.txns)
              if (t.id != pending.id) t,
          ];
    emit(
      FinanceState.loaded(
        month: _month,
        summary: data.summary,
        balance: data.balance,
        segment: _segment,
        groups: groupTransactionsByDay(visible),
        categories: data.categories,
        categoryFilter: _categoryFilter,
        payerFilter: _payerFilter,
        funds: data.funds,
        pendingDelete: pending,
        myName: _myName,
        partnerName: _partnerName,
        today: _clock.now(),
        receiptIds: _receiptIds,
      ),
    );
  }

  /// Watches both profile rows rather than reading them once: right after
  /// pairing the partner's row is still being mirrored into Drift.
  void _watchNames() {
    unawaited(_myProfileSubscription?.cancel());
    unawaited(_partnerProfileSubscription?.cancel());
    _myProfileSubscription = null;
    _partnerProfileSubscription = null;
    final String? userId = _current.userId;
    final String? partnerId = _current.partnerId;
    if (userId != null) {
      _myProfileSubscription = _db.partnershipDao.watchProfile(userId).listen((
        ProfileRow? me,
      ) {
        final String? name = firstNameOrNull(me?.displayName);
        if (name == _myName) return;
        _myName = name;
        _emitBuilt();
      });
    }
    if (partnerId != null) {
      _partnerProfileSubscription = _db.partnershipDao
          .watchProfile(partnerId)
          .listen((ProfileRow? partner) {
            final String? name = firstNameOrNull(partner?.displayName);
            if (name == _partnerName) return;
            _partnerName = name;
            _emitBuilt();
          });
    }
  }

  Future<void> _flushPendingDelete() async {
    final Transaction? pending = _pendingDelete;
    if (pending == null) return;
    _undoTimer?.cancel();
    _undoTimer = null;
    _pendingDelete = null;
    await _deleteTransaction(pending.id);
  }

  static DateTime _monthStart(DateTime date) => DateTime(date.year, date.month);

  @override
  Future<void> close() async {
    await _flushPendingDelete();
    await _subscription?.cancel();
    await _receiptsSubscription?.cancel();
    await _myProfileSubscription?.cancel();
    await _partnerProfileSubscription?.cancel();
    return super.close();
  }
}
