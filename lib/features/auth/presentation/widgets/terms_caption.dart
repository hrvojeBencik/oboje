import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/links/link_opener.dart';
import '../../../../core/theme/theme.dart';

/// "By continuing you agree to the Terms and Privacy Policy." with the two
/// names tappable; each opens its page in the in-app browser.
class TermsCaption extends StatefulWidget {
  const TermsCaption({super.key, this.opener});

  /// Defaults to the registered [LinkOpener]; tests pass a fake.
  final LinkOpener? opener;

  @override
  State<TermsCaption> createState() => _TermsCaptionState();
}

class _TermsCaptionState extends State<TermsCaption> {
  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => _open(AppConfig.termsUrl);
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => _open(AppConfig.privacyUrl);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  Future<void> _open(String url) async {
    final LinkOpener opener = widget.opener ?? getIt<LinkOpener>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).legalLinkFailed;
    if (!await opener.open(Uri.parse(url))) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle base = context.textStyles.caption;
    final TextStyle link = base.copyWith(
      color: context.colors.accent,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: l10n.termsCaptionLead),
          TextSpan(
            text: l10n.termsCaptionTerms,
            style: link,
            recognizer: _terms,
          ),
          TextSpan(text: l10n.termsCaptionJoin),
          TextSpan(
            text: l10n.termsCaptionPrivacy,
            style: link,
            recognizer: _privacy,
          ),
          TextSpan(text: l10n.termsCaptionEnd),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
