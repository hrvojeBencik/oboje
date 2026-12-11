import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_empty_state.dart';

/// Empty-state sliver for `ReceiptsScreen`, either explaining where receipt
/// photos come from or offering to clear active search/filters.
class ReceiptsEmptySliver extends StatelessWidget {
  const ReceiptsEmptySliver({
    super.key,
    required this.filtered,
    required this.onClear,
  });

  final bool filtered;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SliverFillRemaining(
      hasScrollBody: false,
      child: AppEmptyState(
        title: filtered
            ? l10n.receiptsFilteredEmptyTitle
            : l10n.receiptsEmptyTitle,
        body: filtered
            ? l10n.receiptsFilteredEmptyBody
            : l10n.receiptsEmptyBody,
        actionLabel: filtered ? l10n.receiptsClearFilters : null,
        actionVariant: AppButtonVariant.secondary,
        onAction: filtered ? onClear : null,
      ),
    );
  }
}
