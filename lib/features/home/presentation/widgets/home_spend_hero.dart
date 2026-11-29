import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../../../shared/widgets/app_pressable.dart';
import '../../../finance/domain/entities/month_summary.dart';

/// The one hero on Home (screen 6): what the couple spent together (or the
/// user alone, while they have no partner) in [summary]'s month and how many expenses that was, on the `hero`
/// surface. The amount rolls from zero when the hero first shows. [onTap]
/// opens the Money tab (`HomeBody` supplies it).
class HomeSpendHero extends StatefulWidget {
  const HomeSpendHero({
    super.key,
    required this.summary,
    required this.currency,
    this.onTap,
  });

  final MonthSummary summary;
  final String currency;
  final VoidCallback? onTap;

  @override
  State<HomeSpendHero> createState() => _HomeSpendHeroState();
}

class _HomeSpendHeroState extends State<HomeSpendHero> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final MonthSummary summary = widget.summary;
    final String locale = Localizations.localeOf(context).toString();
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.onHero.withValues(alpha: 0.74),
    );

    return AppPressable(
      key: const Key('homeSpendHero'),
      onTap: widget.onTap,
      builder: (BuildContext context, AppPressState state) => Container(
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
            Text(
              context.isSolo
                  ? l10n.homeSpent(
                      DateFormat('LLLL', locale).format(summary.month),
                    )
                  : l10n.homeSpentTogether(
                      DateFormat('LLLL', locale).format(summary.month),
                    ),
              style: caption,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AppAmountText(
                formatMoney(
                  _shown ? summary.spend : 0,
                  currency: widget.currency,
                ),
                style: context.textStyles.amountXl.copyWith(color: c.onHero),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.homeExpenseCount(summary.expenseCount),
                    style: caption,
                  ),
                ),
                if (widget.onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: c.onHero.withValues(alpha: 0.74),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
