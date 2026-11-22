import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/links/link_opener.dart';
import '../../../../core/theme/theme.dart';
import 'settings_group.dart';

/// The LEGAL group: Terms of use and Privacy policy, each opened in the
/// in-app browser, and the anonymous usage data switch (only when Pulse
/// analytics runs in this build).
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
        if (Analytics.isEnabled) const _AnalyticsRow(),
      ],
    );
  }
}

/// Switch for anonymous product analytics. On by default; off calls
/// `Pulse.setOptOut(true)`, which the SDK remembers across launches and
/// which also clears signals not sent yet.
class _AnalyticsRow extends StatefulWidget {
  const _AnalyticsRow();

  @override
  State<_AnalyticsRow> createState() => _AnalyticsRowState();
}

class _AnalyticsRowState extends State<_AnalyticsRow> {
  late bool _on = !Analytics.optedOut;

  void _set(bool on) {
    setState(() => _on = on);
    unawaited(Analytics.setOptOut(!on));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsRow(
      key: const Key('settingsAnalyticsRow'),
      onTap: () => _set(!_on),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.settingsAnalytics, style: context.textStyles.label),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  l10n.settingsAnalyticsHint,
                  style: context.textStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space3),
          Switch(value: _on, onChanged: _set),
        ],
      ),
    );
  }
}
