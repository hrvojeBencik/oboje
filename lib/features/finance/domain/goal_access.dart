/// The single place that decides whether a fund may get a savings goal.
///
/// Always true today. The free tier will later allow one goal: gate it here
/// (e.g. take the number of funds that already have one and compare it with
/// the plan's limit). `FundFormSheet` hides its goal rows, and `saveFund`
/// drops the goal fields, whenever this returns false.
bool canCreateGoal() => true;
