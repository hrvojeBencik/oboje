import '../../../../core/di/injection.dart';
import '../../domain/entities/fund.dart';
import '../../domain/usecases/create_fund_use_case.dart';
import '../../domain/usecases/update_fund_use_case.dart';

/// Creates a fund, or updates [existing] when non-null — `FundFormSheet`'s
/// (fund_form_sheet.dart) Save action, kept out of that file to stay
/// within its line budget.
Future<void> saveFund({
  required Fund? existing,
  required String name,
  required String icon,
  required int? targetAmount,
  required DateTime? deadline,

  /// False when the free tier's one goal is already used by another fund
  /// (`canCreateGoal`).
  bool goalAllowed = true,
}) {
  if (!goalAllowed) {
    // Goals are gated: keep whatever the fund already has, add nothing.
    targetAmount = existing?.targetAmount;
    deadline = existing?.deadline;
  }
  if (existing == null) {
    return getIt<CreateFundUseCase>()(
      name: name,
      icon: icon,
      targetAmount: targetAmount,
      deadline: deadline,
    );
  }
  return getIt<UpdateFundUseCase>()(
    existing.id,
    name: name,
    icon: icon,
    targetAmount: targetAmount,
    clearTargetAmount: targetAmount == null,
    deadline: deadline,
    clearDeadline: deadline == null,
  );
}
