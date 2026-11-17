import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/category.dart';
import '../../domain/spending_overview.dart';

part 'spending_overview_state.freezed.dart';

/// UI state for `SpendingOverviewCubit`.
@freezed
sealed class SpendingOverviewState with _$SpendingOverviewState {
  const factory SpendingOverviewState.loading() = SpendingOverviewLoading;

  /// [month] is the first of the month shown; [canGoNext] is false on the
  /// current month. [myPaid]/[partnerPaid]/[sharedPaid] are the overview's
  /// per-payer totals from the signed-in user's point of view. [today] is
  /// `Clock.now()` at the last rebuild. [selectedCategoryId] is the
  /// category whose expenses are expanded (an empty string stands for
  /// "no category").
  const factory SpendingOverviewState.loaded({
    required DateTime month,
    required bool canGoNext,
    required SpendingOverview overview,
    required SpendComparison comparison,
    required Map<String, Category> categoriesById,
    required int myPaid,
    required int partnerPaid,
    required int sharedPaid,
    String? myName,
    String? partnerName,
    String? selectedCategoryId,
    required DateTime today,
  }) = SpendingOverviewLoaded;

  const factory SpendingOverviewState.error() = SpendingOverviewError;
}
