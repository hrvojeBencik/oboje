import 'package:freezed_annotation/freezed_annotation.dart';

part 'month_summary.freezed.dart';

/// Derived totals for one calendar month (spec §4.2). [settleUp] is
/// signed from the current user's perspective: positive means the
/// partner owes the current user, negative means the current user owes
/// the partner. Computed as `(paidByUser1 − paidByUser2) / 2` over the
/// month's expenses (`shared` is ignored), sign-flipped when the current
/// user is user2.
@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required DateTime month,
    required int spend,
    required int income,
    required int settleUp,
  }) = _MonthSummary;
}
