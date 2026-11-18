import '../../../core/di/injection.dart';
import '../../../core/plus/plus_access.dart';

/// Whether a fund may get a savings goal, decided by `PlusAccess`: Plus
/// has no limit, the free tier allows one. [existingGoals] is how many
/// goals the other funds already have. `FundFormSheet` shows its goal rows
/// as a Plus entry point (opening the paywall) and `saveFund` keeps a
/// fund's goal fields unchanged whenever this returns false.
bool canCreateGoal({int existingGoals = 0}) =>
    getIt<PlusAccess>().canCreateGoal(existingGoals);
