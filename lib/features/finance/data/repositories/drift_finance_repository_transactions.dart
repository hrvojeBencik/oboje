part of 'drift_finance_repository.dart';

/// Transaction CRUD for [DriftFinanceRepository], split out to stay
/// within that file's line budget. Not a standalone `FinanceRepository`
/// implementation: relies on `_db`, `_current` and `_clock` being
/// supplied by the class it's mixed into.
mixin _TransactionsMixin {
  AppDatabase get _db;
  CurrentPartnership get _current;
  Clock get _clock;

  Stream<List<Transaction>> watchTransactions({
    DateTime? from,
    DateTime? to,
    String? categoryId,
    String? fundId,
    Payer? paidBy,
  }) {
    final partnershipId = _current.requirePartnershipId();
    return _db.financeDao
        .watchTransactions(
          partnershipId,
          from: from,
          to: to,
          categoryId: categoryId,
          fundId: fundId,
          paidBy: paidBy,
        )
        .map(_visible);
  }

  Stream<List<Transaction>> watchTransactionsInMonth(DateTime month) {
    final partnershipId = _current.requirePartnershipId();
    return _db.financeDao
        .watchTransactions(
          partnershipId,
          from: DateTime(month.year, month.month),
          toExclusive: DateTime(month.year, month.month + 1),
        )
        .map(_visible);
  }

  Stream<List<Transaction>> watchExpensesInRange({
    required DateTime from,
    required DateTime toExclusive,
    String? categoryId,
  }) {
    final partnershipId = _current.requirePartnershipId();
    return _db.financeDao
        .watchExpensesInRange(
          partnershipId,
          from: from,
          toExclusive: toExclusive,
          categoryId: categoryId,
        )
        .map(_visible);
  }

  /// Settlements (1.0's "Settle up" transfers) still sync and stay in the
  /// database, but the app no longer shows them anywhere.
  static List<Transaction> _visible(List<TransactionRow> rows) => [
    for (final row in rows)
      if (row.type != TransactionType.settlement) row.toEntity(),
  ];

  Stream<Transaction?> watchTransaction(String transactionId) => _db.financeDao
      .watchTransaction(transactionId)
      .map((row) => row?.toEntity());

  Future<Transaction> addTransaction({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    required DateTime occurredOn,
    int user1ShareBps = 5000,
    String? note,
    String? sourceItemId,
    DateTime? warrantyUntil,
  }) async {
    final partnershipId = _current.requirePartnershipId();
    if (type == TransactionType.fundWithdrawal && fundId != null) {
      final balance = await _db.financeDao.fundBalance(fundId);
      if (amount > balance) throw const FinanceFailure('insufficient_funds');
    }

    final now = _clock.now();
    final id = newId();
    await _db.financeDao.upsertTransaction(
      TransactionsCompanion.insert(
        id: id,
        partnershipId: partnershipId,
        createdBy: _current.userId!,
        createdAt: now,
        updatedAt: now,
        amount: amount,
        type: type,
        categoryId: Value(categoryId),
        fundId: Value(fundId),
        paidBy: paidBy,
        occurredOn: dateOnly(occurredOn),
        user1ShareBps: Value(user1ShareBps),
        note: Value(note),
        sourceItemId: Value(sourceItemId),
        warrantyUntil: Value(
          warrantyUntil == null ? null : dateOnly(warrantyUntil),
        ),
      ),
    );
    return (await _db.financeDao.getTransaction(id))!.toEntity();
  }

  Future<void> updateTransaction(
    String transactionId, {
    int? amount,
    TransactionType? type,
    String? categoryId,
    bool clearCategory = false,
    String? fundId,
    bool clearFund = false,
    Payer? paidBy,
    DateTime? occurredOn,
    int? user1ShareBps,
    String? note,
    bool clearNote = false,
    DateTime? warrantyUntil,
    bool clearWarranty = false,
  }) async {
    final row = await _db.financeDao.requireTransaction(transactionId);
    final updated = row.copyWith(
      amount: amount ?? row.amount,
      type: type ?? row.type,
      categoryId: clearCategory ? const Value(null) : optionalValue(categoryId),
      fundId: clearFund ? const Value(null) : optionalValue(fundId),
      paidBy: paidBy ?? row.paidBy,
      occurredOn: occurredOn == null ? row.occurredOn : dateOnly(occurredOn),
      user1ShareBps: user1ShareBps ?? row.user1ShareBps,
      note: clearNote ? const Value(null) : optionalValue(note),
      warrantyUntil: clearWarranty
          ? const Value(null)
          : optionalValue(
              warrantyUntil == null ? null : dateOnly(warrantyUntil),
            ),
      updatedAt: _clock.now(),
    );
    await _db.financeDao.upsertTransaction(updated.toCompanion(false));
  }

  Future<void> deleteTransaction(String transactionId) =>
      _db.financeDao.softDeleteTransaction(transactionId, _clock.now());
}
