import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_amount_text.dart';
import '../../domain/recurring_overview.dart';

/// The top of the Recurring screen, on the `hero` surface: what goes out
/// every month (bills and subscriptions, monthly equivalents), the same
/// as a yearly figure, and how much of it is subscriptions. The amount
/// rolls from zero when the card first shows, and again on every change.
class RecurringSummaryCard extends StatefulWidget {
  const RecurringSummaryCard({
    super.key,
    required this.overview,
    required this.currency,
  });

  final RecurringOverview overview;
  final String currency;

  @override
  State<RecurringSummaryCard> createState() => _RecurringSummaryCardState();
}

class _RecurringSummaryCardState extends State<RecurringSummaryCard> {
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
    final RecurringOverview o = widget.overview;
    final TextStyle caption = context.textStyles.caption.copyWith(
      color: c.onHero.withValues(alpha: 0.74),
    );
    String money(int minor) => formatMoney(minor, currency: widget.currency);

    final List<String> details = <String>[
      l10n.recurringPerYear(money(o.monthlySpend * 12)),
      if (o.subscriptionCount > 0)
        '${l10n.recurringSubscriptionCount(o.subscriptionCount)} · '
            '${l10n.recurringPerMonth(money(o.subscriptionsMonthly))}',
    ];

    return Container(
      key: const Key('recurringSummary'),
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
          Text(l10n.recurringEveryMonth, style: caption),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: AppAmountText(
              money(_shown ? o.monthlySpend : 0),
              style: context.textStyles.amountXl.copyWith(color: c.onHero),
            ),
          ),
          AnimatedSwitcher(
            duration: AppMotion.durationFast,
            switchInCurve: AppMotion.easeStandard,
            switchOutCurve: AppMotion.easeExit,
            child: Column(
              key: ValueKey<String>(details.join()),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final String d in details) Text(d, style: caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
