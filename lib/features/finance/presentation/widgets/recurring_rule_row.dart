import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/db/converters.dart' show Frequency;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/fund.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/recurring_overview.dart';
import 'category_monogram.dart';
import 'recurring_rule_style.dart';

/// One row in `RecurringScreen`'s list: a category/fund monogram, a
/// title (the rule's note, falling back to the category/fund name) and
/// caption ("Monthly · in 3 days" within two weeks, else "Monthly · next
/// 1 Oct"; "Paused" when off), the amount, and an active `Switch`. A
/// paused row fades back so the active ones lead.
class RecurringRuleRow extends StatelessWidget {
  const RecurringRuleRow({
    super.key,
    required this.rule,
    required this.category,
    required this.fund,
    required this.currency,
    required this.now,
    this.showDivider = true,
    this.onTap,
    required this.onActiveChanged,
  });

  final RecurringRule rule;
  final Category? category;
  final Fund? fund;
  final String currency;

  /// Today, for the countdown.
  final DateTime now;
  final bool showDivider;
  final VoidCallback? onTap;
  final ValueChanged<bool> onActiveChanged;

  String _frequencyLabel(AppLocalizations l10n) => switch (rule.frequency) {
    Frequency.weekly => l10n.frequencyWeekly,
    Frequency.monthly => l10n.frequencyMonthly,
    Frequency.yearly => l10n.frequencyYearly,
  };

  /// Within two weeks a countdown reads better than a date.
  String _when(AppLocalizations l10n, BuildContext context) {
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String caption = '${_frequencyLabel(l10n)} · ${_when(l10n, context)}';

    return Column(
      children: [
        InkWell(
          onTap: onTap == null
              ? null
              : () {
                  AppHaptics.tap();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space4,
              vertical: 14,
            ),
            child: Row(
              children: [
                AnimatedOpacity(
                  opacity: rule.isActive ? 1 : 0.45,
                  duration: AppMotion.durationBase,
                  curve: AppMotion.easeStandard,
                  child: CategoryMonogram(
                    name: rule.monogramName(category, fund),
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        rule.title(category, fund),
                        style: context.textStyles.label,
                      ),
                      Text(caption, style: context.textStyles.caption),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.space3),
                AnimatedDefaultTextStyle(
                  duration: AppMotion.durationBase,
                  curve: AppMotion.easeStandard,
                  style: context.textStyles.label.copyWith(
                    color: rule.isActive
                        ? context.colors.text
                        : context.colors.textMuted,
                  ),
                  child: Text(
                    formatMoney(
                      rule.signedAmount,
                      currency: currency,
                      showSign: rule.showSign,
                    ),
                  ),
                ),
                Switch(
                  value: rule.isActive,
                  activeTrackColor: context.colors.accent,
                  onChanged: (bool v) {
                    AppHaptics.selection();
                    onActiveChanged(v);
                  },
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: context.colors.line),
      ],
    );
  }
}
