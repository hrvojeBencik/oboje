import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';

void main() {
  test('every invite carries the download link and the code', () async {
    for (final Locale locale in AppLocalizations.supportedLocales) {
      final AppLocalizations l10n = await AppLocalizations.delegate.load(
        locale,
      );
      final String message = l10n.pairingInviteMessage('Oboje', 'K7Q2MX');

      expect(
        message,
        contains('https://oboje.app/get'),
        reason: '$locale invite has no download link',
      );
      expect(message, contains('K7Q2MX'), reason: '$locale invite lost code');
    }
  });
}
