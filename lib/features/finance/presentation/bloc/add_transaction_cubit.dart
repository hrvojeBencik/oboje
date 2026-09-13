import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/db/converters.dart' show Payer, TransactionType;
import '../../../../core/session/current_partnership.dart';
import '../../../../core/util/clock.dart';
import '../../../../core/util/money.dart';
import '../../data/combine_latest.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/finance_failure.dart';
import '../../domain/usecases/add_transaction_use_case.dart';
import '../../domain/usecases/update_transaction_use_case.dart';
import '../../domain/usecases/watch_categories_use_case.dart';
import '../../domain/usecases/watch_funds_use_case.dart';
import '../../domain/usecases/watch_transactions_use_case.dart';
import 'add_transaction_prefill.dart';
import 'add_transaction_state.dart';

typedef _CategoriesAndFunds = ({List<Category> categories, List<Fund> funds});
typedef _SheetData = ({
  List<Category> categories,
  List<Fund> funds,
  List<Transaction> txns,
});

/// Drives `AddTransactionSheet`: numpad-driven amount entry, category/fund
/// selection (most-used-first), payer, date, note and submit. [prefill]
/// is an optional `@factoryParam`, so this is resolved with
/// `getIt<AddTransactionCubit>(param1: prefill)`.
@injectable
class AddTransactionCubit extends Cubit<AddTransactionState> {
  AddTransactionCubit(
    @factoryParam this.prefill,
    this._watchCategories,
    this._watchFunds,
    this._watchTransactions,
    this._addTransaction,
    this._updateTransaction,
    this._clock,
    this._current,
    this._db,
  ) : super(
        AddTransactionState.editing(
          type: prefill?.initialType ?? AddTransactionType.expense,
          amountInput: prefill?.amountMinor == null
              ? ''
              : amountInputFromMinor(prefill!.amountMinor!),
          categoryId: prefill?.categoryId,
          fundId: prefill?.fundId,
          payer:
              prefill?.payer ?? (_current.isUser1 ? Payer.user1 : Payer.user2),
          date: prefill?.occurredOn ?? _clock.now(),
          note: prefill?.note ?? '',
        ),
      );

  final AddTransactionPrefill? prefill;
  final WatchCategoriesUseCase _watchCategories;
  final WatchFundsUseCase _watchFunds;
  final WatchTransactionsUseCase _watchTransactions;
  final AddTransactionUseCase _addTransaction;
  final UpdateTransactionUseCase _updateTransaction;
  final Clock _clock;
  final CurrentPartnership _current;
  final AppDatabase _db;

  StreamSubscription<_SheetData>? _subscription;

  /// The `Payer` value representing the signed-in user.
  Payer get mePayer => _current.isUser1 ? Payer.user1 : Payer.user2;

  /// The `Payer` value representing the partner.
  Payer get partnerPayer => _current.isUser1 ? Payer.user2 : Payer.user1;

  /// Whether this sheet is editing an existing transaction (opened via
  /// `AddTransactionPrefill.existing`) rather than creating one.
  bool get isEditing => prefill?.editing != null;

  /// Whether the type segment is pinned (see `AddTransactionPrefill.
  /// fixedType`) and shouldn't respond to taps.
  bool get typeLocked => prefill?.fixedType != null;

  /// Subscribes to the live categories/funds/recent-transactions streams
  /// (the last 90 days, for the most-used-first ordering) and kicks off a
  /// one-shot load of the partner's display name. Safe to call again; the
  /// previous subscription is cancelled first.
  void start() {
    unawaited(_subscription?.cancel());
    final DateTime since = _clock.now().subtract(const Duration(days: 90));
    _subscription =
        combineLatest(
          combineLatest(
            _watchCategories(),
            _watchFunds(),
            (List<Category> c, List<Fund> f) => (categories: c, funds: f),
          ),
          _watchTransactions(from: since),
          (_CategoriesAndFunds cf, List<Transaction> txns) =>
              (categories: cf.categories, funds: cf.funds, txns: txns),
        ).listen((_SheetData data) {
          final AddTransactionState current = state;
          if (current is! AddTransactionEditing) return;
          emit(
            current.copyWith(
              categories: _orderedByUsage(data.categories, data.txns),
              funds: data.funds,
            ),
          );
        });
    unawaited(_loadPartnerName());
  }

  void typeChanged(AddTransactionType type) {
    if (typeLocked) return;
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(type: type, categoryId: null, fundId: null));
  }

  /// Numpad key handler: digits, `','` and `'backspace'`. Strips leading
  /// zeros (`'0'` then `'5'` -> `'5'`, not `'05'`), allows at most one
  /// comma, and ignores digits once two decimals have been typed.
  void keyPressed(String key) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(
      current.copyWith(amountInput: applyNumpadKey(current.amountInput, key)),
    );
  }

  void selectCategory(String categoryId) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(categoryId: categoryId));
  }

  void selectFund(String fundId) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(fundId: fundId));
  }

  void selectPayer(Payer payer) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(payer: payer));
  }

  void selectDate(DateTime date) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(date: date));
  }

  void noteChanged(String note) {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    emit(current.copyWith(note: note));
  }

  /// Validates, then either updates the transaction being edited
  /// ([isEditing]) or calls `addTransaction`: `fund` always maps to
  /// `fundDeposit` with `Payer.shared` (deposits are always shared)
  /// unless [AddTransactionPrefill.fixedType] pins a different type (e.g.
  /// Withdraw's `fundWithdrawal`, or an edit's original type). Does
  /// nothing (no state change) if the amount isn't a positive number, or
  /// a category/fund hasn't been chosen — the sheet's Save button is
  /// disabled in that case, so this is a defensive no-op, not the
  /// primary guard.
  Future<void> submit() async {
    final AddTransactionState current = state;
    if (current is! AddTransactionEditing) return;
    final int? amount = parseMoney(current.amountInput);
    if (amount == null || amount <= 0) return;
    final bool isFund = current.type == AddTransactionType.fund;
    if (isFund && current.fundId == null) return;
    if (!isFund && current.categoryId == null) return;

    emit(current.copyWith(submitting: true));
    final TransactionType type =
        prefill?.fixedType ??
        switch (current.type) {
          AddTransactionType.expense => TransactionType.expense,
          AddTransactionType.income => TransactionType.income,
          AddTransactionType.fund => TransactionType.fundDeposit,
        };
    final String? categoryId = isFund ? null : current.categoryId;
    final String? fundId = isFund ? current.fundId : null;
    final Payer paidBy = isFund ? Payer.shared : current.payer;
    final String? note = current.note.trim().isEmpty
        ? null
        : current.note.trim();
    try {
      final Transaction? editing = prefill?.editing;
      if (editing != null) {
        await _updateTransaction(
          editing.id,
          amount: amount,
          type: type,
          categoryId: categoryId,
          clearCategory: isFund,
          fundId: fundId,
          clearFund: !isFund,
          paidBy: paidBy,
          occurredOn: current.date,
          note: note,
          clearNote: note == null,
        );
        emit(
          AddTransactionState.saved(
            editing.copyWith(
              amount: amount,
              type: type,
              categoryId: categoryId,
              fundId: fundId,
              paidBy: paidBy,
              occurredOn: current.date,
              note: note,
            ),
          ),
        );
        return;
      }
      final Transaction transaction = await _addTransaction(
        amount: amount,
        type: type,
        categoryId: categoryId,
        fundId: fundId,
        paidBy: paidBy,
        occurredOn: current.date,
        note: note,
        sourceItemId: prefill?.sourceItemId,
      );
      emit(AddTransactionState.saved(transaction));
    } on FinanceFailure catch (e) {
      emit(AddTransactionState.failure(e.code));
    } catch (_) {
      emit(const AddTransactionState.failure('unknown'));
    }
  }

  Future<void> _loadPartnerName() async {
    final String? partnerId = _current.partnerId;
    final ProfileRow? partner = partnerId == null
        ? null
        : await _db.partnershipDao.getProfile(partnerId);
    final AddTransactionState current = state;
    if (current is AddTransactionEditing) {
      emit(current.copyWith(partnerName: partner?.displayName));
    }
  }

  static List<Category> _orderedByUsage(
    List<Category> categories,
    List<Transaction> transactions,
  ) {
    final Map<String, int> counts = {};
    for (final Transaction t in transactions) {
      final String? id = t.categoryId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    final List<Category> sorted = [...categories];
    sorted.sort((a, b) {
      final int diff = (counts[b.id] ?? 0) - (counts[a.id] ?? 0);
      return diff != 0 ? diff : a.name.compareTo(b.name);
    });
    return sorted;
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
