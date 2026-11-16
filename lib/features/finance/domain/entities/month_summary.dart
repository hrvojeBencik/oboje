import 'package:freezed_annotation/freezed_annotation.dart';

part 'month_summary.freezed.dart';

/// Derived totals for one calendar month (spec §4.2): what was spent
/// together and the income. Who owes whom is not monthly; it is the
/// running balance (`RunningBalance`, ../balance.dart).
@freezed
abstract class MonthSummary with _$MonthSummary {
  const factory MonthSummary({
    required DateTime month,
    required int spend,
    required int income,
  }) = _MonthSummary;
}
