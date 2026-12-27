import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../auth/presentation/guest_account_prompt.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import 'settings_group.dart';

/// The ACCOUNT group for a guest, in place of the profile: everything is only
/// on this phone, create an account or sign in, or delete it all.
class SettingsGuestSection extends StatelessWidget {
  const SettingsGuestSection({super.key});

  Future<void> _erase(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.settingsGuestEraseTitle,
      body: l10n.settingsGuestEraseBody,
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.settingsGuestEraseConfirm,
    );
    if (confirmed) await getIt<SessionCubit>().eraseGuest();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsAccountSection,
      rows: [
        SettingsRow(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsGuestTitle, style: context.textStyles.label),
              Text(l10n.settingsGuestHint, style: context.textStyles.caption),
            ],
          ),
        ),
        SettingsRow(
          key: const Key('settingsGuestAccount'),
          showChevron: true,
          onTap: () => openGuestAccount(GuestAccountSource.settings),
          child: Text(
            l10n.settingsGuestAccount,
            style: context.textStyles.label.copyWith(
              color: context.colors.accentText,
            ),
          ),
        ),
        SettingsRow(
          key: const Key('settingsGuestErase'),
          onTap: () => _erase(context),
          child: Text(
            l10n.settingsGuestErase,
            style: context.textStyles.label.copyWith(
              color: context.colors.negative,
            ),
          ),
        ),
      ],
    );
  }
}
