import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/util/locale_case.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/fund.dart';
import '../../domain/fund_goal.dart';

/// The one line that says how to reach [fund]'s goal by its date ("Save
/// €85,00 a month to reach it by June 2027", "The target date has
/// passed"), or null when there is nothing to say: no goal, no date, or the
/// goal is already reached.
String? goalPlanLine(
  AppLocalizations l10n,
  Fund fund, {
  required String currency,
  DateTime? today,
}) {
  final GoalPlan plan = goalPlan(
    balance: fund.balance,
    target: fund.targetAmount,
    deadline: fund.deadline,
    today: today ?? DateTime.now(),
  );
  return switch (plan) {
    GoalPlanNone() || GoalPlanReached() => null,
    GoalPlanPassed() => l10n.fundDatePassed,
    GoalPlanMonthly(:final int monthly, :final DateTime by) =>
      l10n.fundSaveMonthly(
        formatMoney(monthly, currency: currency),
        _goalMonth(l10n.localeName, by),
      ),
  };
}

/// "€1.240,00 of €3.000,00".
String goalAmountLine(
  AppLocalizations l10n,
  Fund fund, {
  required String currency,
}) => l10n.fundOf(
  formatMoney(fund.balance, currency: currency),
  formatMoney(fund.targetAmount ?? 0, currency: currency),
);

/// "June 2027" in [locale]; lower-case in the languages that write month
/// names that way, as it sits inside a sentence.
String _goalMonth(String locale, DateTime by) {
  final String text = DateFormat('LLLL yyyy', locale).format(by);
  final String language = locale.split(RegExp('[_-]')).first;
  if (language == 'en' || language == 'de') return text;
  return lowerCase(text, languageCode: language);
}
