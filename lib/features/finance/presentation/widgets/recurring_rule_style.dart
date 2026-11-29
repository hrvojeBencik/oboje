import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../../core/db/converters.dart' show TransactionType;
import '../../../../core/l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/recurring_overview.dart';

/// When [rule] next charges, relative to [now]: "Paused" when off; within
/// two weeks a countdown ("today", "in 3 days"), which reads better than
/// a date, else "next 1 Oct".
String recurringWhen(BuildContext context, RecurringRule rule, DateTime now) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  if (!rule.isActive) return l10n.recurringPaused;
  final int days = daysUntil(rule.nextRunOn, now);
  if (days == 0) return l10n.recurringDueToday;
  if (days == 1) return l10n.recurringDueTomorrow;
  if (days <= 14) return l10n.recurringDueInDays(days);
  return l10n.nextRun(
    DateFormat(
      'd MMM',
      Localizations.localeOf(context).toString(),
    ).format(rule.nextRunOn),
  );
}

/// Pure display rules for `RecurringRuleRow` (recurring_rule_row.dart),
/// mirroring `TransactionRowStyle`
/// (transaction_row_style.dart).
extension RecurringRuleStyle on RecurringRule {
  String monogramName(Category? category, Fund? fund) =>
      category?.name ?? fund?.name ?? '';

  /// The row's title: the rule's own note when set, otherwise its
  /// category/fund name.
  String title(Category? category, Fund? fund) {
    if (note != null && note!.isNotEmpty) return note!;
    return monogramName(category, fund);
  }

  int get signedAmount => type == TransactionType.expense ? -amount : amount;

  bool get showSign =>
      type == TransactionType.income || type == TransactionType.fundDeposit;
}
