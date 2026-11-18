import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../profile/domain/entities/profile.dart';
import 'settings_group.dart';
import '../../../../core/util/locale_case.dart';

/// The PROFILE group in `Settings.dc.html`: avatar, display name, email.
class SettingsProfileSection extends StatelessWidget {
  const SettingsProfileSection({super.key, required this.profile, this.email});

  final Profile? profile;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = profile?.displayName ?? '';
    final String initials = name.isEmpty ? '?' : upperCase(name[0]);
    return SettingsGroup(
      caption: l10n.settingsProfileSection,
      rows: [
        SettingsRow(
          child: Row(
            children: [
              AppAvatar(initials: initials),
              const SizedBox(width: AppSpacing.space4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: context.textStyles.label),
                  if (email != null)
                    Text(email!, style: context.textStyles.caption),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
