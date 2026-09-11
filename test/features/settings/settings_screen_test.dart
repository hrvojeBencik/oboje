import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:twogether_app/features/profile/domain/entities/profile.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/settings/presentation/screens/settings_screen.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpSettings(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'unpaired user sees Sign out and their profile name, but not Disconnect',
    (tester) async {
      (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
        const Profile(userId: 'test-user', displayName: 'Mia'),
      );
      (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
        null,
      );

      await pumpSettings(tester);

      expect(find.text('Sign out'), findsOneWidget);
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Disconnect'), findsNothing);
    },
  );

  testWidgets(
    'user with a pending (not yet active) partnership does not crash and '
    'still hides Disconnect',
    (tester) async {
      (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
        const Profile(userId: 'test-user', displayName: 'Mia'),
      );
      final PartnershipRepository partnerships = getIt<PartnershipRepository>();
      await partnerships.create(currency: 'EUR');

      await pumpSettings(tester);

      expect(find.text('Sign out'), findsOneWidget);
      expect(find.text('Mia'), findsOneWidget);
      expect(find.text('Disconnect'), findsNothing);
    },
  );
}
