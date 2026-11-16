import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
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
    final AppColorTokens c = context.colors;
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.onHero.withValues(alpha: 0.74),
    );
    // The one hero on Home (BalanceHero README): `hero` surface,
    // `radius-lg`, `space-5` padding, the amount in `amount-xl` rolling
    // when it changes. It still shows this month's spend, not yet the
    // running balance.
    return Semantics(
      button: true,
      child: AppPressable(
        onTap: () => AutoTabsRouter.of(context).setActiveIndex(2),
        pressedScale: 0.98,
        builder: (BuildContext context, AppPressState state) => Container(
          key: const Key('homeMonthHero'),
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.space5),
          decoration: BoxDecoration(
            color: c.hero,
            borderRadius: BorderRadius.circular(AppRadius.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.space2,
            children: [
              Text(l10n.thisMonth, style: caption),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AppAmountText(
                  formatMoney(month.spend, currency: currency),
                  style: context.textStyles.amountXl.copyWith(color: c.onHero),
                ),
              ),
              Text(
                settleUpLabel(l10n, month.settleUp, currency, partnerName),
                style: caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
