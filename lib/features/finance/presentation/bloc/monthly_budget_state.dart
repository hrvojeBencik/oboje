import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/monthly_budget.dart';

part 'monthly_budget_state.freezed.dart';

/// UI state for [MonthlyBudgetCubit]: `loading` until the first read of the
/// current month's transactions/categories completes (so the empty prompt
/// never flashes before a set limit appears), `empty` when no limit is set,
/// and `active` with the live derived [MonthlyBudget].
@freezed
sealed class MonthlyBudgetState with _$MonthlyBudgetState {
  const factory MonthlyBudgetState.loading() = MonthlyBudgetLoading;
  const factory MonthlyBudgetState.empty() = MonthlyBudgetEmpty;
  const factory MonthlyBudgetState.active(MonthlyBudget budget) =
      MonthlyBudgetActive;
}
