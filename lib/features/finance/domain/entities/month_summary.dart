import 'package:freezed_annotation/freezed_annotation.dart';

part 'month_summary.freezed.dart';

/// Derived totals for one calendar month (spec §4.2). [rawDifference] and
/// [settleUp] are both signed from the current user's perspective:
/// positive means the partner owes the current user, negative means the
/// current user owes the partner. [rawDifference] is
/// `paidByUser1 − paidByUser2` over the month's expenses (`shared` is
/// ignored), adjusted by any `settlement` transfers already recorded
/// (sign-flipped when the current user is user2); [settleUp] is half of
/// that — the amount still owed by whichever side is short — and is
/// what `FinanceCubit.settleUp` records as a `settlement` transaction
/// (not [rawDifference], which is twice the owed amount): a settlement
/// of `X` paid by the debtor shifts [rawDifference] by `2 * X`, so
/// recording the real-world owed amount (`X == settleUp.abs()`) is
/// exactly what's needed to close the gap. See
/// `DriftFinanceRepository._summarize` for the exact formula.
@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required DateTime month,
    required int spend,
    required int income,
    required int settleUp,
    required int rawDifference,
  }) = _MonthSummary;
}
