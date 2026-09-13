import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../finance/domain/entities/month_summary.dart';
import '../../../finance/presentation/widgets/settle_up_line.dart';

/// "This month" card: spend total and the settle-up line (spec §4.2),
/// matching `Main.dc.html`. There is no monthly target in v1, so unlike
/// the mockup's budget progress bar this only shows spend + settle-up.
/// Tapping switches to the Finance tab.
class HomeMonthCard extends StatelessWidget {
  const HomeMonthCard({
    super.key,
    required this.month,
    required this.currency,
    required this.partnerName,
  });

  final MonthSummary month;
  final String currency;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: () => AutoTabsRouter.of(context).setActiveIndex(2),
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSizes.s4,
        children: [
          Text(l10n.thisMonth, style: AppTextStyles.caption),
          Text(
            formatMoney(month.spend, currency: currency),
            style: AppTextStyles.amount(28),
          ),
          Text(
            settleUpLabel(l10n, month.settleUp, currency, partnerName),
            style: AppTextStyles.caption.copyWith(color: AppColors.finance),
          ),
        ],
      ),
    );
  }
}
