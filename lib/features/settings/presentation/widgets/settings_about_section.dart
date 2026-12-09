import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import 'settings_group.dart';

/// The ABOUT group on Settings: currently holds the "What's new" row opening
/// the release notes history screen.
class SettingsAboutSection extends StatelessWidget {
  const SettingsAboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsAboutSection,
      rows: <Widget>[
        SettingsRow(
          key: const Key('settingsWhatsNewRow'),
          showChevron: true,
          onTap: () => unawaited(context.router.push(WhatsNewRoute())),
          child: Text(l10n.whatsNewTitle, style: context.textStyles.label),
        ),
      ],
    );
  }
}
