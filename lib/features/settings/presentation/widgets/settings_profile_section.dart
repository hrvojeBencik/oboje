import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../profile/domain/entities/profile.dart';
import 'settings_group.dart';

/// The PROFILE group in `Settings.dc.html`: avatar, display name, email.
class SettingsProfileSection extends StatelessWidget {
  const SettingsProfileSection({super.key, required this.profile, this.email});

  final Profile? profile;
  final String? email;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String name = profile?.displayName ?? '';
    final String initials = name.isEmpty ? '?' : name[0].toUpperCase();
    return SettingsGroup(
      caption: l10n.settingsProfileSection,
      rows: [
        SettingsRow(
          child: Row(
            children: [
              AppAvatar(initials: initials),
              const SizedBox(width: AppSizes.s16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppTextStyles.label),
                  if (email != null) Text(email!, style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
