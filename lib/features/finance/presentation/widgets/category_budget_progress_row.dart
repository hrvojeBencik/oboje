import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/category_budget.dart';
import '../../domain/monthly_budget.dart';

/// One category's monthly budget progress row inside `CategoryBudgetsCard`.
class CategoryBudgetProgressRow extends StatelessWidget {
  const CategoryBudgetProgressRow({
    super.key,
    required this.progress,
    required this.currency,
    required this.onTap,
  });

  final CategoryBudgetProgress progress;
  final String currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    String money(int v) => formatMoney(v, currency: currency);

    final Color toneColor = switch (progress.tone) {
      MonthlyBudgetTone.normal => c.accent,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    final Color statusColor = switch (progress.tone) {
      MonthlyBudgetTone.normal => c.textMuted,
      MonthlyBudgetTone.warning => c.warning,
      MonthlyBudgetTone.over => c.negative,
    };
    final String status = progress.isOver
        ? l10n.monthlyBudgetOver(money(progress.overBy))
        : l10n.monthlyBudgetLeft(money(progress.remaining));

    return AppPressable(
      key: Key('categoryBudgetRow:${progress.category.id}'),
      onTap: onTap,
      pressedScale: 0.98,
      builder: (BuildContext context, AppPressState _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space1,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  progress.category.name,
                  style: context.textStyles.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              AppTabularText(
                status,
                style: context.textStyles.caption.copyWith(color: statusColor),
              ),
            ],
          ),
          AppProgressBar(value: progress.fraction, color: toneColor),
          AppTabularText(
            l10n.budgetOf(money(progress.spent), money(progress.limit)),
            style: context.textStyles.caption,
          ),
        ],
      ),
    );
  }
}
