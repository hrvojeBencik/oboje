import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/entities/fund.dart';
import '../../domain/fund_goal.dart';
import 'fund_goal_hero.dart';

/// A fund with a goal gets [FundGoalHero] (ring, celebration) instead.
///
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
    if (hasGoal(fund)) return FundGoalHero(fund: fund, currency: currency);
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
      padding: const EdgeInsets.all(AppSpacing.space6),
      child: Column(
        spacing: AppSpacing.space3,
        children: [
          Text(l10n.fundBalanceLabel, style: context.textStyles.caption),
          AppTabularText(
            formatMoney(fund.balance, currency: currency),
            style: context.textStyles.amountXl,
          ),
          if (target != null) ...[
            AppProgressBar(value: fund.balance / target),
            Text(progressCaption!, style: context.textStyles.caption),
          ],
        ],
      ),
    );
  }
}
