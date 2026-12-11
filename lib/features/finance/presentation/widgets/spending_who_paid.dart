import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_section_header.dart';

/// "Who paid": a two-part bar sized by what each of you paid, with
/// "You paid €X · Ana paid €Y" under it. Joint payments (neither of you in
/// particular) get a third, muted part only when there are any.
/// [partnerName] is the partner's first name.
class SpendingWhoPaid extends StatelessWidget {
  const SpendingWhoPaid({
    super.key,
    required this.myPaid,
    required this.partnerPaid,
    required this.sharedPaid,
    required this.partnerName,
    required this.currency,
  });

  final int myPaid;
  final int partnerPaid;
  final int sharedPaid;
  final String partnerName;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    final String mine = l10n.overviewYouPaid(
      formatMoney(myPaid, currency: currency),
    );
    final String theirs = l10n.overviewPartnerPaid(
      partnerName,
      formatMoney(partnerPaid, currency: currency),
    );
    final String joint = l10n.overviewSharedPaid(
      formatMoney(sharedPaid, currency: currency),
    );
    final List<(int, Color)> parts = <(int, Color)>[
      (myPaid, c.me),
      (partnerPaid, c.partner),
      (sharedPaid, c.textMuted),
    ];
    final bool any = parts.any(((int, Color) p) => p.$1 > 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.overviewWhoPaid),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Semantics(
            container: true,
            label: <String>[mine, theirs, if (sharedPaid > 0) joint].join(', '),
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                  child: SizedBox(
                    height: 10,
                    child: Row(
                      key: const Key('spendingWhoPaidBar'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: any ? 2 : 0,
                      children: [
                        if (!any)
                          Expanded(child: ColoredBox(color: c.surfaceAlt))
                        else
                          for (final (int, Color) p in parts)
                            if (p.$1 > 0)
                              Expanded(
                                flex: p.$1,
                                child: ColoredBox(color: p.$2),
                              ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                Wrap(
                  spacing: AppSpacing.space3,
                  runSpacing: AppSpacing.space1,
                  children: [
                    _Legend(color: c.me, text: mine),
                    _Legend(color: c.partner, text: theirs),
                    if (sharedPaid > 0)
                      _Legend(color: c.textMuted, text: joint),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.space1 + 2),
        Flexible(child: Text(text, style: context.textStyles.caption)),
      ],
    );
  }
}
