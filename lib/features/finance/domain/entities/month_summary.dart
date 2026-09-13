import 'package:freezed_annotation/freezed_annotation.dart';

part 'month_summary.freezed.dart';

/// Derived totals for one calendar month (spec §4.2). [rawDifference] and
/// [settleUp] are both signed from the current user's perspective:
/// positive means the partner owes the current user, negative means the
/// current user owes the partner. [rawDifference] is
/// `paidByUser1 − paidByUser2` (sign-flipped when the current user is
/// user2) over the month's expenses (`shared` is ignored); [settleUp] is
/// half of that — the amount each side is short by — and is only used
/// for display. Recording a settle-up transfer must move
/// [rawDifference.abs()], not [settleUp.abs()]: inserting an expense of
/// `X` paid by the debtor shifts the difference by `2 * X`, so closing a
/// gap of [rawDifference] requires `X == rawDifference.abs()` (which
/// equals `2 * settleUp.abs()`).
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
