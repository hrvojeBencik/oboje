import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_progress_bar.dart';
import '../../domain/entities/fund.dart';

/// A savings goal (FundCard README): name in `heading` with a `caption`
/// line (deadline and percent saved), a "Goal reached" badge once the
/// balance meets the target, then saved in `title` against the target in
/// muted `heading`, and the progress track.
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

    final List<String> caption = <String>[
      if (fund.deadline != null)
        l10n.fundDeadline(DateFormat('d MMM yyyy').format(fund.deadline!)),
      if (target != null && !goalReached)
        '${(progress.clamp(0.0, 1.0) * 100).round()}%',
    ];

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.space2,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      fund.name,
                      style: context.textStyles.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (caption.isNotEmpty)
                      Text(
                        caption.join(' · '),
                        style: context.textStyles.caption,
                      ),
                  ],
                ),
              ),
              if (goalReached) ...[
                const SizedBox(width: AppSpacing.space2),
                AppBadge(label: l10n.goalReached, tone: AppBadgeTone.linked),
              ],
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                formatMoney(fund.balance, currency: currency),
                style: context.textStyles.title.copyWith(
                  fontFeatures: AppTypography.tabularFigures,
                ),
              ),
              if (target != null)
                Text(
                  formatMoney(target, currency: currency),
                  style: context.textStyles.heading.copyWith(
                    color: context.colors.textMuted,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
            ],
          ),
          if (target != null) AppProgressBar(value: progress),
        ],
      ),
    );
  }
}
