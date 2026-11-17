import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';

/// A calm card under the Money header that opens the spending overview of
/// the month being shown.
class SpendingOverviewEntry extends StatelessWidget {
  const SpendingOverviewEntry({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      child: AppCard(
        onTap: () =>
            context.router.push(SpendingOverviewRoute(initialMonth: month)),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizing.tapTarget),
          child: Row(
            children: [
              Icon(Icons.donut_large_outlined, color: c.accentText),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.overviewEntryTitle,
                      style: context.textStyles.bodyLg,
                    ),
                    Text(
                      l10n.overviewEntrySubtitle,
                      style: context.textStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: c.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
