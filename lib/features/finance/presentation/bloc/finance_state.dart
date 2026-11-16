import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/db/converters.dart' show Payer;
import '../../domain/balance.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/month_summary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/transaction_day_group.dart';

part 'finance_state.freezed.dart';

/// Which half of `FinanceScreen`'s segmented control is showing, matching
/// `FinanceTransactions.dc.html` / `FinanceFunds.dc.html`.
enum FinanceSegment { transactions, funds }

/// UI state for `FinanceCubit` (finance_cubit.dart).
@freezed
sealed class FinanceState with _$FinanceState {
  const factory FinanceState.loading() = FinanceLoading;

  /// [month] is the first of the calendar month currently shown; [balance]
  /// is the running balance over all months, independent of [month]; [groups]
  /// are [transactions] (already filtered by [categoryFilter]/
  /// [payerFilter], excluding [pendingDelete]) bucketed by day. [funds]
  /// backs the Funds segment. [partnerName] is `null` until the one-shot
  /// profile lookup resolves. [today] is `Clock.now()` at the last
  /// rebuild, so day-group labels (`TransactionGroup._label`) can tell
  /// "today"/"yesterday" without calling `DateTime.now()` themselves.
  /// [receiptIds] are the transactions that have a receipt photo.
  const factory FinanceState.loaded({
    required DateTime month,
    required MonthSummary summary,
    required RunningBalance balance,
    required FinanceSegment segment,
    required List<TransactionDayGroup> groups,
    required List<Category> categories,
    String? categoryFilter,
    Payer? payerFilter,
    required List<Fund> funds,
    Transaction? pendingDelete,
    String? myName,
    String? partnerName,
    required DateTime today,
    @Default(<String>{}) Set<String> receiptIds,
  }) = FinanceLoaded;

  const factory FinanceState.error() = FinanceError;
}
