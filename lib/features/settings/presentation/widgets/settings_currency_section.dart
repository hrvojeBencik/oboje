import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/currency_catalogue.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../shared/widgets/app_currency_picker_sheet.dart';
import '../bloc/change_currency_cubit.dart';
import 'settings_group.dart';

/// The PARTNERSHIP group in `Settings.dc.html`: the currency row (tap to
/// pick another; both partners switch after a confirmation) and a
/// "Categories" row pushing `CategoriesRoute`. While the user is [solo]
/// nothing in it speaks of a partner.
class SettingsCurrencySection extends StatelessWidget {
  const SettingsCurrencySection({
    super.key,
    required this.currency,
    this.solo = false,
    this.onChanged,
  });

  final String currency;
  final bool solo;

  /// Called after the currency was changed, so the screen can reload.
  final VoidCallback? onChanged;

  Future<void> _pickCurrency(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String? selected = await showCurrencyPickerSheet(
      context,
      selected: currency,
    );
    if (selected == null || selected == currency || !context.mounted) return;

    final ChangeCurrencyCubit cubit = getIt<ChangeCurrencyCubit>();
    try {
      if (cubit.isOffline) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.settingsCurrencyOffline)),
        );
        return;
      }
      final String name = currencyByCode(selected)?.name ?? selected;
      final bool confirmed = await showAppConfirmDialog(
        context,
        title: l10n.settingsCurrencyChangeTitle(selected),
        body: solo
            ? l10n.settingsCurrencyChangeBodySolo(name)
            : l10n.settingsCurrencyChangeBody(name),
        cancelLabel: l10n.settingsCancel,
        confirmLabel: l10n.settingsCurrencyChangeConfirm,
      );
      if (!confirmed) return;
      switch (await cubit.change(selected)) {
        case ChangeCurrencyStatus.changed:
          AppHaptics.success();
          onChanged?.call();
        case ChangeCurrencyStatus.offline:
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.settingsCurrencyOffline)),
          );
        case ChangeCurrencyStatus.failed:
          messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
        default:
          break;
      }
    } finally {
      await cubit.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: solo
          ? l10n.settingsSpaceSection
          : l10n.settingsPartnershipSection,
      rows: [
        SettingsRow(
          showChevron: true,
          onTap: () => _pickCurrency(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.settingsCurrencyLabel, style: context.textStyles.label),
              Text(
                currency,
                style: context.textStyles.label.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ],
          ),
        ),
        SettingsRow(
          showChevron: true,
          onTap: () => context.router.push(const CategoriesRoute()),
          child: Text(l10n.categoriesTitle, style: context.textStyles.label),
        ),
      ],
    );
  }
}
