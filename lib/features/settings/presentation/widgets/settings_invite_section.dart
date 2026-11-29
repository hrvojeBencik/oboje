import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import 'settings_group.dart';

/// The PARTNER group while the user is on their own: one row that opens the
/// invite screen, where they share their code or enter their partner's.
class SettingsInviteSection extends StatelessWidget {
  const SettingsInviteSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsPartnerSection,
      rows: [
        SettingsRow(
          showChevron: true,
          onTap: () => context.router.push(PairingRoute()),
          child: Row(
            children: [
              Icon(
                Icons.person_add_alt_outlined,
                size: AppSizing.iconSmall,
                color: context.colors.accentText,
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsInvitePartner,
                      style: context.textStyles.label,
                    ),
                    Text(
                      l10n.settingsInvitePartnerHint,
                      style: context.textStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
