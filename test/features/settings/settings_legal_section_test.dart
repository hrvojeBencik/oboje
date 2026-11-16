import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/settings/presentation/widgets/settings_legal_section.dart';

import '../auth/terms_caption_test.dart' show FakeLinkOpener;

void main() {
  testWidgets('Terms of use and Privacy policy rows open their pages', (
    tester,
  ) async {
    final FakeLinkOpener opener = FakeLinkOpener();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SettingsLegalSection(opener: opener)),
      ),
    );

    await tester.tap(find.text('Terms of use'));
    await tester.tap(find.text('Privacy policy'));

    expect(opener.opened, [
      Uri.parse('https://oboje.app/terms'),
      Uri.parse('https://oboje.app/privacy'),
    ]);
  });
}
