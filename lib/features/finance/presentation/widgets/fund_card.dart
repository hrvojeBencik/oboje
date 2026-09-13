import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/entities/fund.dart';
import 'category_monogram.dart';

/// A fund's card in the Funds segment, matching `FinanceFunds.dc.html`:
/// monogram + name, deadline caption, progress bar, and either
/// "€ x of € y" + percent or a "Goal reached" badge once the balance
/// meets or exceeds the target.
class FundCard extends StatelessWidget {
  const FundCard({
    super.key,
    required this.fund,
    required this.currency,
    this.onTap,
  });

  final Fund fund;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? target = fund.targetAmount;
    final double progress = (target == null || target <= 0)
        ? 0
        : fund.balance / target;
    final bool goalReached = target != null && fund.balance >= target;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.s12,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                spacing: AppSizes.s8 + 2,
                children: [
                  CategoryMonogram(name: fund.name),
                  Text(fund.name, style: AppTextStyles.label),
                ],
              ),
              if (fund.deadline != null)
                Text(
                  l10n.fundDeadline(
                    DateFormat('d MMM yyyy').format(fund.deadline!),
                  ),
                  style: AppTextStyles.caption,
                ),
            ],
          ),
          AppProgressBar(value: progress),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                target == null
                    ? formatMoney(fund.balance, currency: currency)
                    : l10n.fundOf(
                        formatMoney(fund.balance, currency: currency),
                        formatMoney(target, currency: currency),
                      ),
                style: AppTextStyles.caption,
              ),
              if (target != null)
                goalReached
                    ? AppBadge(label: l10n.goalReached)
                    : Text(
                        '${(progress.clamp(0.0, 1.0) * 100).round()}%',
                        style: AppTextStyles.caption,
                      ),
            ],
          ),
        ],
      ),
    );
  }
}
