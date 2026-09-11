import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../auth/domain/usecases/sign_out_use_case.dart';
import 'settings_group.dart';

/// The ACCOUNT group in `Settings.dc.html`: sign out. Does not navigate;
/// `SessionCubit` (Task 6) reacts to `AuthRepository.authState` once the
/// session actually ends.
class SettingsAccountSection extends StatelessWidget {
  const SettingsAccountSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsAccountSection,
      rows: [
        SettingsRow(
          onTap: getIt<SignOutUseCase>().call,
          child: Text(l10n.settingsSignOut, style: AppTextStyles.label),
        ),
      ],
    );
  }
}
