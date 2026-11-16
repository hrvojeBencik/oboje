import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/links/link_opener.dart';
import '../../../../core/theme/theme.dart';
import 'settings_group.dart';

/// The LEGAL group: Terms of use and Privacy policy, each opened in the
/// in-app browser.
class SettingsLegalSection extends StatelessWidget {
  const SettingsLegalSection({super.key, this.opener});

  /// Defaults to the registered [LinkOpener]; tests pass a fake.
  final LinkOpener? opener;

  Future<void> _open(BuildContext context, String url) async {
    final LinkOpener link = opener ?? getIt<LinkOpener>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).legalLinkFailed;
    if (!await link.open(Uri.parse(url))) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsGroup(
      caption: l10n.settingsLegalSection,
      rows: [
        SettingsRow(
          showChevron: true,
          onTap: () => _open(context, AppConfig.termsUrl),
          child: Text(l10n.settingsTerms, style: context.textStyles.label),
        ),
        SettingsRow(
          showChevron: true,
          onTap: () => _open(context, AppConfig.privacyUrl),
          child: Text(l10n.settingsPrivacy, style: context.textStyles.label),
        ),
      ],
    );
  }
}
