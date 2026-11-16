import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:twogether_app/features/profile/domain/entities/profile.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/settings/presentation/screens/settings_screen.dart';

/// Pumps a real screen (Settings) under each theme mode and checks that
/// what it paints comes from that theme's tokens.
void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
      null,
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  final Map<ThemeMode, AppColorTokens> cases = <ThemeMode, AppColorTokens>{
    ThemeMode.light: AppColorTokens.light,
    ThemeMode.dark: AppColorTokens.dark,
  };

  for (final MapEntry<ThemeMode, AppColorTokens> c in cases.entries) {
    testWidgets('Settings in ${c.key.name} paints with the ${c.key.name} '
        'tokens', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: c.key,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      );
      await tester.pumpAndSettle();

      final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, c.value.bg);

      final BuildContext context = tester.element(find.text('Mia'));
      expect(context.colors, same(c.value));

      final RichText name = tester.widget<RichText>(
        find.descendant(of: find.text('Mia'), matching: find.byType(RichText)),
      );
      expect(name.text.style!.color, c.value.text);
      expect(name.text.style!.fontFamily, AppTypography.fontFamily);

      final RichText caption = tester.widget<RichText>(
        find.descendant(
          of: find.text('PROFILE'),
          matching: find.byType(RichText),
        ),
      );
      expect(caption.text.style!.color, c.value.textMuted);
    });
  }
}
