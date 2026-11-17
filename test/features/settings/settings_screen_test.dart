import 'package:flutter/material.dart';
import 'package:twogether_app/core/haptics/app_haptics.dart';
import 'package:twogether_app/core/haptics/haptics_cubit.dart';
import 'package:twogether_app/core/haptics/haptics_store.dart';
import 'package:twogether_app/core/testing/fake_haptics_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/testing/fake_theme_mode_store.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/core/theme/theme_mode_cubit.dart';
import 'package:twogether_app/core/theme/theme_mode_store.dart';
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
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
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

  testWidgets(
    'Appearance offers System, Light and Dark, and saves the choice',
    (tester) async {
      (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
        const Profile(userId: 'test-user', displayName: 'Mia'),
      );
      (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
        null,
      );

      await pumpSettings(tester);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<ThemeMode>(ThemeMode.dark)),
        100,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        ),
      );

      expect(find.text('APPEARANCE'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(getIt<ThemeModeCubit>().state, ThemeMode.system);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      expect(getIt<ThemeModeCubit>().state, ThemeMode.dark);
      expect(
        (getIt<ThemeModeStore>() as FakeThemeModeStore).saved,
        ThemeMode.dark,
      );
    },
  );

  testWidgets('the Haptics switch turns AppHaptics off and saves the choice', (
    tester,
  ) async {
    await pumpSettings(tester);
    expect(find.text('Haptics'), findsOneWidget);
    expect(AppHaptics.enabled, isTrue);

    await tester.tap(find.byKey(const Key('settingsHapticsRow')));
    await tester.pump();

    expect(AppHaptics.enabled, isFalse);
    expect(getIt<HapticsCubit>().state, isFalse);
    expect((getIt<HapticsStore>() as FakeHapticsStore).saved, isFalse);
    AppHaptics.enabled = true;
  });
}
