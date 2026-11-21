import 'package:freezed_annotation/freezed_annotation.dart';

part 'month_summary.freezed.dart';

/// Derived totals for one calendar month (spec §4.2): what was spent
/// together, how many expenses that was, and the income.
@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required DateTime month,
    required int spend,
    required int income,
    required int expenseCount,
  }) = _MonthSummary;
}
