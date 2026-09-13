import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/entities/fund.dart';

/// The balance/progress hero at the top of `FundDetailScreen`, matching
/// `FundDetail.dc.html`: "BALANCE" caption, the big amount, a progress
/// bar and "€ x to go · by {date}" (or "Goal reached" once met) — only
/// when the fund has a target amount.
class FundHeroCard extends StatelessWidget {
  const FundHeroCard({super.key, required this.fund, required this.currency});

  final Fund fund;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int? target = fund.targetAmount;
    final DateTime? deadline = fund.deadline;
    final String? deadlineCaption = deadline == null
        ? null
        : l10n.fundDeadline(DateFormat('d MMM yyyy').format(deadline));

    String? progressCaption;
    if (target != null) {
      final bool reached = fund.balance >= target;
      final String base = reached
          ? l10n.goalReached
          : l10n.toGo(formatMoney(target - fund.balance, currency: currency));
      progressCaption = deadlineCaption == null
          ? base
          : '$base · $deadlineCaption';
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSizes.s24),
      child: Column(
        spacing: AppSizes.s12,
        children: [
          Text(l10n.fundBalanceLabel, style: AppTextStyles.caption),
          Text(
            formatMoney(fund.balance, currency: currency),
            style: AppTextStyles.amount(40),
          ),
          if (target != null) ...[
            AppProgressBar(value: fund.balance / target),
            Text(progressCaption!, style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}
