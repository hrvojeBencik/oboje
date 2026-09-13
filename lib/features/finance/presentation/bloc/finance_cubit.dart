import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart'
    show CategoryKind, Payer, TransactionType;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/month_summary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/transaction_day_group.dart';
import '../../domain/usecases/add_category_use_case.dart';
import '../../domain/usecases/add_transaction_use_case.dart';
import '../../domain/usecases/delete_transaction_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/watch_month_summary_use_case.dart';
import '../../domain/usecases/watch_transactions_use_case.dart';
import 'finance_state.dart';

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
});

/// Drives `FinanceScreen`: the live month summary/transactions/categories/
/// funds streams, segment + category/payer filters, month navigation,
/// delete-with-undo (pattern from `ListsCubit`,
/// ../../../lists/presentation/bloc/lists_cubit.dart) and settle-up
/// (spec §5.2: a `settlement` transaction for `|summary.settleUp|` — the
/// amount actually owed, not `rawDifference`, which is twice that —
/// paid by whichever side the balance says owes the other, under a
/// system "Settle up" category found by name or created on demand). A
/// `settlement` is a transfer, not spend: it's excluded from
/// `MonthSummary.spend` (see `DriftFinanceRepository._summarize`),
/// unlike the old approach of recording it as an `expense`, which
/// double-counted the settled amount as spend for the month.
@injectable
class FinanceCubit extends Cubit<FinanceState> {
  FinanceCubit(
    this._watchMonthSummary,
    this._watchTransactions,
    this._watchCategories,
    this._watchFunds,
    this._deleteTransaction,
    this._addCategory,
    this._addTransaction,
    this._clock,
    this._current,
    this._db,
  ) : super(const FinanceState.loading());

  final WatchMonthSummaryUseCase _watchMonthSummary;
  final WatchTransactionsUseCase _watchTransactions;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;
  final DeleteTransactionUseCase _deleteTransaction;
  final AddCategoryUseCase _addCategory;
  final AddTransactionUseCase _addTransaction;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;

  /// Delay before a pending delete is actually sent to the repository.
  /// See `ListsCubit.undoDelay` for why this is mutable.
  static Duration undoDelay = const Duration(seconds: 8);

  StreamSubscription<_AllData>? _subscription;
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
    unawaited(_loadPartnerName());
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

  /// Inserts the balancing `settlement` transaction described above,
  /// zeroing `summary.settleUp`. A no-op while the balance is already
  /// zero. The inserted amount is `summary.settleUp.abs()` — the amount
  /// actually owed — not `summary.rawDifference.abs()`, which is twice
  /// that (see `MonthSummary.rawDifference`): a `settlement` moves the
  /// balance by twice its amount, unlike an `expense`, so recording the
  /// real owed amount is what's needed to close the gap. [note] is the
  /// transaction note to record (callers pass the localized
  /// `settleUpNote` string, since a `Cubit` has no
  /// `BuildContext`/`AppLocalizations` of its own).
  Future<void> settleUp({String? note}) async {
    final _AllData? data = _lastData;
    if (data == null || data.summary.settleUp == 0) return;
    Category? category;
    for (final Category c in data.categories) {
      if (c.name == 'Settle up') category = c;
    }
    category ??= await _addCategory(
      name: 'Settle up',
      icon: 'wallet',
      color: '#7A6F68',
      kind: CategoryKind.expense,
    );
    final bool partnerOwesMe = data.summary.settleUp > 0;
    final Payer me = _current.isUser1 ? Payer.user1 : Payer.user2;
    final Payer partner = _current.isUser1 ? Payer.user2 : Payer.user1;
    await _addTransaction(
      amount: data.summary.settleUp.abs(),
      type: TransactionType.settlement,
      categoryId: category.id,
      paidBy: partnerOwesMe ? partner : me,
      occurredOn: _clock.now(),
      note: note,
    );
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
          _watchFunds(),
          (_WithCategories wc, List<Fund> funds) => (
            summary: wc.summary,
            txns: wc.txns,
            categories: wc.categories,
            funds: funds,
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
      ),
    );
  }

  Future<void> _loadPartnerName() async {
    final String? userId = _current.userId;
    final String? partnerId = _current.partnerId;
    final ProfileRow? me = userId == null
        ? null
        : await _db.partnershipDao.getProfile(userId);
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    _myName = me?.displayName;
    _partnerName = partner?.displayName;
    _emitBuilt();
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
    return super.close();
  }
}
