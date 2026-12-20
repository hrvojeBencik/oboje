part of 'drift_finance_repository.dart';

/// Recurring-rule CRUD and materialization for [DriftFinanceRepository],
/// split out to stay within that file's line budget. Not a standalone
/// `FinanceRepository` implementation: relies on `_db`, `_current` and
/// `_clock` being supplied by the class it's mixed into.
mixin _RecurringMixin {
  AppDatabase get _db;
  CurrentPartnership get _current;
  Clock get _clock;

  Stream<List<RecurringRule>> watchRules() {
    final partnershipId = _current.requirePartnershipId();
    return _db.recurringRulesDao
        .watchRules(partnershipId)
        .map((rows) => [for (final row in rows) row.toEntity()]);
  }

  Future<RecurringRule> addRule({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    String? note,
    required Frequency frequency,
    required DateTime nextRunOn,
    bool isSubscription = false,
  }) async {
    final partnershipId = _current.requirePartnershipId();
    final now = _clock.now();
    final id = newId();
    await _db.recurringRulesDao.upsertRule(
      RecurringRulesCompanion.insert(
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
        note: Value(note),
        frequency: frequency,
        nextRunOn: dateOnly(nextRunOn),
        isSubscription: Value(isSubscription),
      ),
    );
    return (await _db.recurringRulesDao.getRule(id))!.toEntity();
  }

  /// Records a transaction that repeats: the rule and its first
  /// occurrence are written together. The rule starts at [occurredOn], and
  /// the transaction takes the id `materializeDueRules` would derive for
  /// that occurrence, so the materializer recognises it as already there
  /// (the unique index skips it) and only advances the rule, creating the
  /// missed occurrences if [occurredOn] is in the past.
  Future<Transaction> addRecurringTransaction({
    required int amount,
    required TransactionType type,
    String? categoryId,
    String? fundId,
    required Payer paidBy,
    required DateTime occurredOn,
    String? note,
    String? sourceItemId,
    DateTime? warrantyUntil,
    required Frequency frequency,
  }) async {
    assert(
      type == TransactionType.expense ||
          type == TransactionType.income ||
          type == TransactionType.fundDeposit,
      'only expenses, income and fund deposits can repeat',
    );
    final partnershipId = _current.requirePartnershipId();
    final firstOn = dateOnly(occurredOn);
    final id = await _db.transaction(() async {
      final rule = await addRule(
        amount: amount,
        type: type,
        categoryId: categoryId,
        fundId: fundId,
        paidBy: paidBy,
        note: note,
        frequency: frequency,
        nextRunOn: firstOn,
      );
      final now = _clock.now();
      final id = deterministicId(rule.id, dateOnlyToJson(firstOn));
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
          occurredOn: firstOn,
          note: Value(note),
          recurringRuleId: Value(rule.id),
          sourceItemId: Value(sourceItemId),
          warrantyUntil: Value(
            warrantyUntil == null ? null : dateOnly(warrantyUntil),
          ),
        ),
      );
      return id;
    });
    await materializeDueRules(_clock.now());
    return (await _db.financeDao.getTransaction(id))!.toEntity();
  }

  Future<void> updateRule(
    String ruleId, {
    int? amount,
    TransactionType? type,
    String? categoryId,
    bool clearCategory = false,
    String? fundId,
    bool clearFund = false,
    Payer? paidBy,
    String? note,
    bool clearNote = false,
    Frequency? frequency,
    DateTime? nextRunOn,
    bool? isSubscription,
  }) async {
    final row = await _db.recurringRulesDao.requireRule(ruleId);
    final updated = row.copyWith(
      amount: amount ?? row.amount,
      type: type ?? row.type,
      categoryId: clearCategory ? const Value(null) : optionalValue(categoryId),
      fundId: clearFund ? const Value(null) : optionalValue(fundId),
      paidBy: paidBy ?? row.paidBy,
      note: clearNote ? const Value(null) : optionalValue(note),
      frequency: frequency ?? row.frequency,
      nextRunOn: nextRunOn == null ? row.nextRunOn : dateOnly(nextRunOn),
      isSubscription: isSubscription ?? row.isSubscription,
      updatedAt: _clock.now(),
    );
    await _db.recurringRulesDao.upsertRule(updated.toCompanion(false));
  }

  Future<void> setRuleActive(String ruleId, bool isActive) async {
    final row = await _db.recurringRulesDao.requireRule(ruleId);
    final updated = row.copyWith(isActive: isActive, updatedAt: _clock.now());
    await _db.recurringRulesDao.upsertRule(updated.toCompanion(false));
  }

  Future<void> deleteRule(String ruleId) =>
      _db.recurringRulesDao.softDeleteRule(ruleId, _clock.now());

  /// Materializes every due rule (spec §4.1), one DB transaction per
  /// rule: each missed occurrence is inserted via
  /// `FinanceDao.tryInsertMaterialized` (silently skipped if it already
  /// exists, via the unique `(recurring_rule_id, occurred_on)` index),
  /// and `nextRunOn` is advanced regardless, so a rule can never get
  /// stuck retrying an occurrence that was already materialized.
  ///
  /// Both partners' devices run this materializer independently, so the
  /// same (rule, occurrence date) pair can be produced on each device
  /// around the same time. The materialized transaction's id is derived
  /// deterministically from the rule id and the occurrence date
  /// ([deterministicId]) rather than [newId], so both devices land on the
  /// exact same id: the local unique index still dedupes a re-run on one
  /// device, and the remote upsert converges the two devices' rows into
  /// one instead of leaving an orphaned duplicate on whichever device
  /// loses the race.
  Future<int> materializeDueRules(DateTime today) async {
    final partnershipId = _current.requirePartnershipId();
    final dueRows = await _db.recurringRulesDao.due(partnershipId, today);
    var inserted = 0;

    for (final row in dueRows) {
      final runs = materializeRecurring([row.toEntity()], today);
      if (runs.isEmpty) continue;
      final run = runs.single;

      inserted += await _db.transaction(() async {
        var count = 0;
        for (final occurredOn in run.occurrences) {
          final now = _clock.now();
          final ok = await _db.financeDao.tryInsertMaterialized(
            TransactionsCompanion.insert(
              id: deterministicId(run.rule.id, dateOnlyToJson(occurredOn)),
              partnershipId: partnershipId,
              createdBy: row.createdBy,
              createdAt: now,
              updatedAt: now,
              amount: run.rule.amount,
              type: run.rule.type,
              categoryId: Value(run.rule.categoryId),
              fundId: Value(run.rule.fundId),
              paidBy: run.rule.paidBy,
              occurredOn: occurredOn,
              note: Value(run.rule.note),
              recurringRuleId: Value(run.rule.id),
            ),
          );
          if (ok) count++;
        }
        await _db.recurringRulesDao.markRun(
          row.id,
          run.nextRunOn,
          _clock.now(),
        );
        return count;
      });
    }

    return inserted;
  }
}
