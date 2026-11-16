import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/links/link_opener.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/auth/presentation/widgets/terms_caption.dart';

class FakeLinkOpener implements LinkOpener {
  final List<Uri> opened = [];
  bool result = true;

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return result;
  }
}

void main() {
  late FakeLinkOpener opener;

  setUp(() => opener = FakeLinkOpener());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: TermsCaption(opener: opener)),
    ),
  );

  Future<void> tapWord(WidgetTester tester, String word) async {
    await tester.tapOnText(find.textRange.ofSubstring(word));
    await tester.pump();
  }

  testWidgets('shows the full sentence', (tester) async {
    await pump(tester);

    expect(
      find.textContaining(
        'By continuing you agree to the Terms and Privacy Policy.',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('Terms opens the terms page', (tester) async {
    await pump(tester);
    await tapWord(tester, 'Terms');

    expect(opener.opened, [Uri.parse('https://oboje.app/terms')]);
  });

  testWidgets('Privacy Policy opens the privacy page', (tester) async {
    await pump(tester);
    await tapWord(tester, 'Privacy Policy');

    expect(opener.opened, [Uri.parse('https://oboje.app/privacy')]);
  });

  testWidgets('a link that cannot be opened shows a message', (tester) async {
    opener.result = false;
    await pump(tester);
    await tapWord(tester, 'Terms');

    expect(
      find.text('Could not open the page. Please try again.'),
      findsOneWidget,
    );
  });
}
