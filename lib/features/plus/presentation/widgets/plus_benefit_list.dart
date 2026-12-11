import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_feature.dart';
import '../../../../core/theme/theme.dart';

/// The icon and title for each [PlusFeature], as shown on the paywall.
({IconData icon, String title}) plusBenefit(
  AppLocalizations l10n,
  PlusFeature feature,
) => switch (feature) {
  PlusFeature.photos => (
    icon: Icons.photo_camera_outlined,
    title: l10n.plusBenefitPhotos,
  ),
  PlusFeature.budgets => (
    icon: Icons.account_balance_wallet_outlined,
    title: l10n.plusBenefitBudgets,
  ),
  PlusFeature.overview => (
    icon: Icons.donut_large_outlined,
    title: l10n.plusBenefitOverview,
  ),
  PlusFeature.goals => (
    icon: Icons.flag_outlined,
    title: l10n.plusBenefitGoals,
  ),
  PlusFeature.widgets => (
    icon: Icons.widgets_outlined,
    title: l10n.plusBenefitWidgets,
  ),
  PlusFeature.phoneCalendars => (
    icon: Icons.calendar_month_outlined,
    title: l10n.plusBenefitPhoneCalendars,
  ),
  PlusFeature.appIcons => (
    icon: Icons.apps_outlined,
    title: l10n.plusBenefitAppIcons,
  ),
  PlusFeature.scan => (
    icon: Icons.document_scanner_outlined,
    title: l10n.plusBenefitScan,
  ),
  PlusFeature.receipts => (
    icon: Icons.receipt_long_outlined,
    title: l10n.plusBenefitReceipts,
  ),
};

/// Features not built yet: gated already, but not advertised on the
/// paywall (App Review rejects a paywall promising what the app lacks).
const Set<PlusFeature> kUnreleasedPlusFeatures = <PlusFeature>{
  PlusFeature.appIcons,
};

/// The advertised [PlusFeature.values] with [first] moved to the front.
List<PlusFeature> plusBenefitOrder(PlusFeature? first) => <PlusFeature>[
  if (first != null && !kUnreleasedPlusFeatures.contains(first)) first,
  for (final PlusFeature f in PlusFeature.values)
    if (f != first && !kUnreleasedPlusFeatures.contains(f)) f,
];

/// The benefit rows. The feature that opened the paywall comes first and
/// sits on an accent-soft plate; [rowBuilder] wraps each row so the sheet
/// can stagger them in.
class PlusBenefitList extends StatelessWidget {
  const PlusBenefitList({
    super.key,
    required this.highlighted,
    this.rowBuilder,
  });

  final PlusFeature? highlighted;
  final Widget Function(int index, Widget row)? rowBuilder;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<PlusFeature> order = plusBenefitOrder(highlighted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space1,
      children: <Widget>[
        for (int i = 0; i < order.length; i++)
          () {
            final Widget row = _BenefitRow(
              key: Key('plusBenefit_${order[i].name}'),
              icon: plusBenefit(l10n, order[i]).icon,
              title: plusBenefit(l10n, order[i]).title,
              highlighted: order[i] == highlighted,
            );
            return rowBuilder == null ? row : rowBuilder!(i, row);
          }(),
      ],
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    super.key,
    required this.icon,
    required this.title,
    required this.highlighted,
  });

  final IconData icon;
  final String title;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      selected: highlighted,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space3,
        ),
        decoration: BoxDecoration(
          color: highlighted ? c.accentSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        ),
        child: Row(
          spacing: AppSpacing.space3,
          children: <Widget>[
            Icon(
              icon,
              size: AppSizing.icon,
              color: highlighted ? c.accentText : c.textMuted,
            ),
            Expanded(
              child: Text(
                title,
                style: context.textStyles.body.copyWith(
                  fontWeight: highlighted ? FontWeight.w600 : null,
                ),
              ),
            ),
            Icon(Icons.check, size: AppSizing.iconSmall, color: c.positive),
          ],
        ),
      ),
    );
  }
}
