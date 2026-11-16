import '../../../core/db/converters.dart' show RepeatRule;
import '../../../core/l10n/app_localizations.dart';

/// The localized name of [rule] ("Never", "Weekly", ...).
String repeatRuleLabel(AppLocalizations l10n, RepeatRule rule) =>
    switch (rule) {
      RepeatRule.never => l10n.repeatNever,
      RepeatRule.daily => l10n.repeatDaily,
      RepeatRule.weekly => l10n.repeatWeekly,
      RepeatRule.everyTwoWeeks => l10n.repeatEveryTwoWeeks,
      RepeatRule.monthly => l10n.repeatMonthly,
      RepeatRule.yearly => l10n.repeatYearly,
    };
