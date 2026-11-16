import '../../../core/db/converters.dart' show Payer, TransactionType;
import 'entities/transaction.dart';

/// user1's share of a transaction in basis points when it is split in half.
const int evenSplitBps = 5000;

/// The two partners' shares of one amount, in minor units.
typedef SplitShares = ({int user1, int user2});

/// Splits [amount] by [user1ShareBps]. The partner who did not pay gets
/// their share rounded down to whole cents; the remainder cent goes to
/// [payer], so the two shares always sum to [amount]. For [Payer.shared]
/// user1 is rounded down and user2 takes the remainder (nobody owes
/// anything there, so it only keeps the sum exact).
SplitShares splitShares({
  required int amount,
  required int user1ShareBps,
  required Payer payer,
}) {
  if (payer == Payer.user1) {
    final int user2 = amount * (10000 - user1ShareBps) ~/ 10000;
    return (user1: amount - user2, user2: user2);
  }
  final int user1 = amount * user1ShareBps ~/ 10000;
  return (user1: user1, user2: amount - user1);
}

/// How much user2 owes user1 because of [t]; negative when user1 owes
/// user2. This is the one place a balance effect is computed.
///
/// - An expense paid by a partner leaves the other partner owing their
///   share ([splitShares]). Paid from the joint pot (`Payer.shared`) it
///   changes nothing.
/// - A settlement is a transfer from the payer to the other partner of
///   its full amount.
/// - Income and fund movements never change the balance.
///
/// Soft-deleted rows are not entities: callers only ever pass live rows.
int owedToUser1(Transaction t) {
  switch (t.type) {
    case TransactionType.expense:
      if (t.paidBy == Payer.shared) return 0;
      final SplitShares s = splitShares(
        amount: t.amount,
        user1ShareBps: t.user1ShareBps,
        payer: t.paidBy,
      );
      return t.paidBy == Payer.user1 ? s.user2 : -s.user1;
    case TransactionType.settlement:
      return switch (t.paidBy) {
        Payer.user1 => t.amount,
        Payer.user2 => -t.amount,
        Payer.shared => 0,
      };
    case TransactionType.income:
    case TransactionType.fundDeposit:
    case TransactionType.fundWithdrawal:
      return 0;
  }
}

/// One calendar month's contribution to the open balance, signed from the
/// signed-in user's view (positive: the partner owes them).
typedef MonthBalance = ({DateTime month, int amount});

/// The running balance between the partners, signed from the signed-in
/// user's view: positive means the partner owes them, negative the
/// reverse, zero is all square.
///
/// [months] lists, oldest first, the months with a non-zero net effect of
/// the transactions dated after the last settlement; [carriedOver] is
/// whatever else makes up [amount] (rows dated on or before the last
/// settlement that were added or edited afterwards), so
/// `amount == carriedOver + Σ months` always holds. [since] is the date
/// of the last settlement, else of the first transaction, else null.
class RunningBalance {
  const RunningBalance({
    required this.amount,
    this.since,
    this.months = const [],
    this.carriedOver = 0,
  });

  static const RunningBalance zero = RunningBalance(amount: 0);

  final int amount;
  final DateTime? since;
  final List<MonthBalance> months;
  final int carriedOver;

  bool get isSettled => amount == 0;

  @override
  bool operator ==(Object other) =>
      other is RunningBalance &&
      other.amount == amount &&
      other.since == since &&
      other.carriedOver == carriedOver &&
      other.months.length == months.length &&
      [for (int i = 0; i < months.length; i++) months[i] == other.months[i]]
          .every((bool e) => e);

  @override
  int get hashCode => Object.hash(amount, since, carriedOver, months.length);
}

/// The running balance over all [transactions] (live rows of the whole
/// partnership), from the point of view of user1 when [isUser1] is true
/// and of user2 otherwise.
RunningBalance computeRunningBalance(
  Iterable<Transaction> transactions, {
  required bool isUser1,
}) {
  final int sign = isUser1 ? 1 : -1;
  DateTime? lastSettlement;
  DateTime? first;
  for (final Transaction t in transactions) {
    if (first == null || t.occurredOn.isBefore(first)) first = t.occurredOn;
    if (t.type == TransactionType.settlement &&
        (lastSettlement == null || t.occurredOn.isAfter(lastSettlement))) {
      lastSettlement = t.occurredOn;
    }
  }
  final Map<DateTime, int> byMonth = {};
  int total = 0;
  for (final Transaction t in transactions) {
    final int effect = sign * owedToUser1(t);
    total += effect;
    if (effect == 0 || t.type == TransactionType.settlement) continue;
    if (lastSettlement != null &&
        !_day(t.occurredOn).isAfter(_day(lastSettlement))) {
      continue;
    }
    final DateTime month = DateTime(t.occurredOn.year, t.occurredOn.month);
    byMonth[month] = (byMonth[month] ?? 0) + effect;
  }
  final List<MonthBalance> months = [
    for (final DateTime m in (byMonth.keys.toList()..sort()))
      if (byMonth[m] != 0) (month: m, amount: byMonth[m]!),
  ];
  final int inMonths = months.fold(0, (int a, MonthBalance m) => a + m.amount);
  return RunningBalance(
    amount: total,
    since: lastSettlement ?? first,
    months: months,
    carriedOver: total - inMonths,
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
