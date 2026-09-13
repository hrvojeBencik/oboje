import 'entities/transaction.dart';

/// Every transaction that occurred on the same calendar [day] (midnight,
/// keeping whatever `DateTime` kind — local or UTC — the transactions
/// themselves use), in the order [FinanceRepository.watchTransactions]
/// (repositories/finance_repository.dart) returned them (newest first).
class TransactionDayGroup {
  const TransactionDayGroup({required this.day, required this.transactions});

  final DateTime day;
  final List<Transaction> transactions;
}

/// Buckets [transactions] by calendar day, most recent day first. Pure
/// data grouping only — `TransactionGroup`
/// (../presentation/widgets/transaction_group.dart) turns [day] into the
/// localized "TODAY · THU 10 SEP" / "YESTERDAY · …" / "MON 8 SEP" caption
/// (spec §5.2).
List<TransactionDayGroup> groupTransactionsByDay(
  List<Transaction> transactions,
) {
  final Map<DateTime, List<Transaction>> byDay = {};
  for (final Transaction t in transactions) {
    final DateTime day = DateTime(
      t.occurredOn.year,
      t.occurredOn.month,
      t.occurredOn.day,
    );
    (byDay[day] ??= <Transaction>[]).add(t);
  }
  final List<DateTime> days = byDay.keys.toList()
    ..sort((DateTime a, DateTime b) => b.compareTo(a));
  return [
    for (final DateTime day in days)
      TransactionDayGroup(day: day, transactions: byDay[day]!),
  ];
}
