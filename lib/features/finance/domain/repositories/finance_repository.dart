import '../../../../core/db/converters.dart'
    show CategoryKind, Frequency, Payer, TransactionType;
import '../entities/category.dart';
import '../entities/fund.dart';
import '../entities/month_summary.dart';
import '../entities/recurring_rule.dart';
import '../entities/transaction.dart';

/// Contract for reading and writing categories, funds, transactions and
/// recurring rules, scoped to the caller's active partnership
/// (`CurrentPartnership`). Implemented by
/// [DriftFinanceRepository](../../data/repositories/drift_finance_repository.dart);
/// tests may provide a fake. See `FinanceFailure`
/// (../finance_failure.dart) for the rule violations some of these
/// methods can throw.
abstract class FinanceRepository {
  /// Categories for the active partnership, live, excluding hidden
  /// (soft-deleted) ones.
  Stream<List<Category>> watchCategories();

  /// Single category lookup, or `null` when missing or soft-deleted.
  Future<Category?> getCategory(String categoryId);

  Future<Category> addCategory({
    required String name,
    required String icon,
    required String color,
    required CategoryKind kind,
  });

  Future<void> renameCategory(String categoryId, String name);

  /// Sets or clears (`null`) a category's monthly budget in minor units.
  /// Throws [ArgumentError] when a non-null amount is not positive.
  Future<void> setCategoryBudget(String categoryId, int? monthlyBudgetMinor);

  /// Soft-deletes the category. Throws `FinanceFailure('category_in_use')`
  /// when any transaction or recurring rule still references it.
  Future<void> deleteCategory(String categoryId);

  /// Funds for the active partnership, live, with [Fund.balance] derived
  /// from their transactions.
  Stream<List<Fund>> watchFunds();

  /// How many funds have a savings goal, not counting [excludingFundId].
  /// The free tier allows one (`canCreateGoal`).
  Future<int> countGoals({String? excludingFundId});

  /// The fund with [fundId], live, or `null` once it doesn't exist or is
  /// soft-deleted.
  Stream<Fund?> watchFund(String fundId);

  Future<Fund> createFund({
    required String name,
    required String icon,
    int? targetAmount,
    DateTime? deadline,
  });

  Future<void> updateFund(
    String fundId, {
    String? name,
    String? icon,
    int? targetAmount,
    bool clearTargetAmount = false,
    DateTime? deadline,
    bool clearDeadline = false,
  });

  /// Soft-deletes the fund. Throws `FinanceFailure('fund_not_empty')`
  /// when its balance isn't zero, or `FinanceFailure('fund_in_use')` when
  /// a recurring rule still references it.
  Future<void> deleteFund(String fundId);

  /// Transactions for the active partnership, live, newest first,
  /// optionally restricted by [from]/[to] (inclusive), [categoryId],
  /// [fundId] or [paidBy].
  Stream<List<Transaction>> watchTransactions({
    DateTime? from,
    DateTime? to,
    String? categoryId,
    String? fundId,
    Payer? paidBy,
  });

  /// The transaction with [transactionId], live, or `null` once it
  /// doesn't exist or is soft-deleted.
  Stream<Transaction?> watchTransaction(String transactionId);

  /// Every transaction of [month]'s calendar month (half-open local range
  /// `[first of month, first of next month)`), live, newest first. One
  /// bounded query: the source for the spending overview.
  Stream<List<Transaction>> watchTransactionsInMonth(DateTime month);

  /// Non-deleted expense transactions in the half-open local range
  /// `[from, toExclusive)`, optionally filtered by [categoryId]. One query
  /// backing spending trends.
  Stream<List<Transaction>> watchExpensesInRange({
    required DateTime from,
    required DateTime toExclusive,
    String? categoryId,
  });

  /// Records a money movement. Throws
  /// `FinanceFailure('insufficient_funds')` when [type] is
  /// `fundWithdrawal` and [amount] exceeds the fund's current balance.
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
  });

  /// [addTransaction] for an expense, income or fund deposit that repeats
  /// every [frequency] from [occurredOn]: creates the recurring rule too,
  /// without ever doubling the first occurrence.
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
  });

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
  });

  Future<void> deleteTransaction(String transactionId);

  /// Spend and income for [month]'s calendar month (spec §4.2), live.
  Stream<MonthSummary> watchMonthSummary(DateTime month);

  /// Recurring rules for the active partnership, live, ordered by next
  /// run date, including inactive ones.
  Stream<List<RecurringRule>> watchRules();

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
  });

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
  });

  Future<void> setRuleActive(String ruleId, bool isActive);

  Future<void> deleteRule(String ruleId);

  /// Materializes every rule due on or before [today] (spec §4.1) into a
  /// transaction per missed occurrence, advancing `nextRunOn` past every
  /// occurrence produced. Idempotent: re-running for the same [today]
  /// inserts nothing more, via the unique `(recurring_rule_id,
  /// occurred_on)` index. Returns the number of transactions inserted.
  Future<int> materializeDueRules(DateTime today);
}
