import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

/// Compact local search field for filtering receipts by note or category name.
class ReceiptsSearchBar extends StatelessWidget {
  const ReceiptsSearchBar({
    super.key,
    required this.controller,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return TextField(
      key: const Key('receiptsSearchField'),
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: context.textStyles.body,
      decoration: InputDecoration(
        hintText: l10n.receiptsSearchHint,
        hintStyle: context.textStyles.body.copyWith(color: c.textMuted),
        filled: true,
        fillColor: c.surface,
        isDense: true,
        prefixIcon: Icon(
          Icons.search,
          size: AppSizing.icon,
          color: c.textMuted,
        ),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                key: const Key('receiptsSearchClear'),
                icon: Icon(
                  Icons.close,
                  size: AppSizing.iconSmall,
                  color: c.textMuted,
                ),
                tooltip: l10n.receiptsClearFilters,
                onPressed: onClear,
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space3,
          vertical: AppSpacing.space3,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: c.line, width: AppSizing.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: c.line, width: AppSizing.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.radiusMd),
          borderSide: BorderSide(color: c.accent, width: AppSizing.hairline),
        ),
      ),
    );
  }
}
