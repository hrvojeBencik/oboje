import '../../../../core/db/converters.dart'
    show Frequency, Payer, TransactionType;
import '../../../../core/di/injection.dart';
import '../../data/recurring_materializer.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/usecases/add_rule_use_case.dart';
import '../../domain/usecases/update_rule_use_case.dart';

/// Creates a rule, or updates [existing] when non-null — `RecurringFormSheet`'s
/// (recurring_form_sheet.dart) Save action, kept out of that file to stay
/// within its line budget. Mirrors `saveFund` (fund_form_actions.dart) /
/// `AddTransactionCubit.submit`'s editing path for the clear-flag
/// convention: [isFund] decides which of [categoryId]/[fundId] is
/// cleared on an update.
///
/// Runs [RecurringMaterializer] right after saving so a rule whose first
/// run is today (or earlier) creates its transaction immediately instead
/// of waiting for the next app launch/resume.
Future<void> saveRule({
  required RecurringRule? existing,
  required int amount,
  required TransactionType type,
  required bool isFund,
  String? categoryId,
  String? fundId,
  required Payer paidBy,
  String? note,
  required Frequency frequency,
  required DateTime nextRunOn,
  bool isSubscription = false,
}) async {
  if (existing == null) {
    await getIt<AddRuleUseCase>()(
      amount: amount,
      type: type,
      categoryId: categoryId,
      fundId: fundId,
      paidBy: paidBy,
      note: note,
      frequency: frequency,
      nextRunOn: nextRunOn,
      isSubscription: isSubscription,
    );
  } else {
    await getIt<UpdateRuleUseCase>()(
      existing.id,
      amount: amount,
      type: type,
      categoryId: categoryId,
      clearCategory: isFund,
      fundId: fundId,
      clearFund: !isFund,
      paidBy: paidBy,
      note: note,
      clearNote: note == null,
      frequency: frequency,
      nextRunOn: nextRunOn,
      isSubscription: isSubscription,
    );
  }
  await getIt<RecurringMaterializer>().run();
}
