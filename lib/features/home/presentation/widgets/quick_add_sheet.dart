import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Opens the quick-add sheet with the three shortcuts from the FabMenu
/// mockup: expense, list item, event. Task 5 swaps this plain sheet for
/// `AppBottomSheet`.
Future<void> showQuickAddSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    builder: (BuildContext sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.quickAddTitle, style: AppTextStyles.title),
              const SizedBox(height: AppSizes.s8),
              ListTile(
                title: Text(l10n.quickAddExpense, style: AppTextStyles.body),
                subtitle: Text(
                  l10n.quickAddExpenseHint,
                  style: AppTextStyles.caption,
                ),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
              ListTile(
                title: Text(l10n.quickAddListItem, style: AppTextStyles.body),
                subtitle: Text(
                  l10n.quickAddListItemHint,
                  style: AppTextStyles.caption,
                ),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
              ListTile(
                title: Text(l10n.quickAddEvent, style: AppTextStyles.body),
                subtitle: Text(
                  l10n.quickAddEventHint,
                  style: AppTextStyles.caption,
                ),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
