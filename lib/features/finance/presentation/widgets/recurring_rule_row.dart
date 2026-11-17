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
import 'category_monogram.dart';
import 'recurring_rule_style.dart';

/// One row in `RecurringScreen`'s list: a category/fund monogram, a
/// title (the rule's note, falling back to the category/fund name) and
/// caption ("Monthly · next 1 Oct"), the amount, and an active `Switch`.
class RecurringRuleRow extends StatelessWidget {
  const RecurringRuleRow({
    super.key,
    required this.rule,
    required this.category,
    required this.fund,
    required this.currency,
    this.showDivider = true,
    this.onTap,
    required this.onActiveChanged,
  });

  final RecurringRule rule;
  final Category? category;
  final Fund? fund;
  final String currency;
  final bool showDivider;
  final VoidCallback? onTap;
  final ValueChanged<bool> onActiveChanged;

  String _frequencyLabel(AppLocalizations l10n) => switch (rule.frequency) {
    Frequency.weekly => l10n.frequencyWeekly,
    Frequency.monthly => l10n.frequencyMonthly,
    Frequency.yearly => l10n.frequencyYearly,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String caption =
        '${_frequencyLabel(l10n)} · '
        '${l10n.nextRun(DateFormat('d MMM').format(rule.nextRunOn))}';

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
                CategoryMonogram(name: rule.monogramName(category, fund)),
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
                Text(
                  formatMoney(
                    rule.signedAmount,
                    currency: currency,
                    showSign: rule.showSign,
                  ),
                  style: context.textStyles.label,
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
