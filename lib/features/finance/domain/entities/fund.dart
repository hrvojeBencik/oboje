import 'package:freezed_annotation/freezed_annotation.dart';

part 'fund.freezed.dart';

/// A savings goal. [balance] is computed by
/// [FinanceRepository](../repositories/finance_repository.dart) from the
/// fund's transactions (Σ deposits − Σ withdrawals), never stored on the
/// row itself.
@freezed
abstract class Fund with _$Fund {
  const factory Fund({
    required String id,
    required String name,
    required String icon,
    int? targetAmount,
    DateTime? deadline,
    @Default(0) int balance,
  }) = _Fund;
}
