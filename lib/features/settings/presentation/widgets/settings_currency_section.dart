import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'settings_group.dart';

/// The PARTNERSHIP group in `Settings.dc.html`, M1 subset: currency
/// (read-only — there is no RPC to change it after creation) and a
/// "Categories" row pushing `CategoriesRoute` (Task 4).
class SettingsCurrencySection extends StatelessWidget {
  const SettingsCurrencySection({super.key, required this.currency});

  final String currency;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsPartnershipSection,
      rows: [
        SettingsRow(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.settingsCurrencyLabel, style: AppTextStyles.label),
              Text(
                currency,
                style: AppTextStyles.label.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        SettingsRow(
          showChevron: true,
          onTap: () => context.router.push(const CategoriesRoute()),
          child: Text(l10n.categoriesTitle, style: AppTextStyles.label),
        ),
      ],
    );
  }
}
