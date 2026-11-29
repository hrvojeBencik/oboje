import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';

part 'recurring_state.freezed.dart';

/// UI state for `RecurringCubit` (recurring_cubit.dart), matching the
/// recurring rules list reached from the Money page's recurring entry.
@freezed
sealed class RecurringState with _$RecurringState {
  const factory RecurringState.loading() = RecurringLoading;

  /// [rules] excludes [pendingDelete] (mirrors `FinanceState.loaded`'s
  /// `groups`); [categories]/[funds] back `RecurringFormSheet`'s chip
  /// row.
  const factory RecurringState.loaded({
    required List<RecurringRule> rules,
    required List<Category> categories,
    required List<Fund> funds,
    RecurringRule? pendingDelete,
  }) = RecurringLoaded;

  const factory RecurringState.error() = RecurringError;
}
