import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/fund.dart';
import '../../domain/entities/transaction.dart';

part 'fund_detail_state.freezed.dart';

/// UI state for `FundDetailCubit` (fund_detail_cubit.dart), matching
/// `FundDetail.dc.html`.
@freezed
sealed class FundDetailState with _$FundDetailState {
  const factory FundDetailState.loading() = FundDetailLoading;

  /// [history] is every transaction against this fund
  /// (`watchTransactions(fundId:)`), newest first. [myName]/[partnerName]
  /// come from a one-shot profile lookup (`null` until loaded).
  const factory FundDetailState.loaded(
    Fund fund,
    List<Transaction> history, {
    String? myName,
    String? partnerName,
  }) = FundDetailLoaded;

  /// The fund doesn't exist (deleted by either partner, or a stale id):
  /// the screen shows nothing and pops back.
  const factory FundDetailState.missing() = FundDetailMissing;
}
