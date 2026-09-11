import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:twogether_app/features/profile/domain/entities/profile.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:twogether_app/features/settings/presentation/screens/settings_screen.dart';

const AuthUser _user = AuthUser(id: 'test-user', email: 'test@twogether.test');

void main() {
  late FakeAuthRepository authRepo;
  late FakeProfileRepository profileRepo;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    authRepo = getIt<AuthRepository>() as FakeAuthRepository;
    profileRepo = getIt<ProfileRepository>() as FakeProfileRepository;
  });

  tearDown(() async {
    await getIt.reset();
  });

  /// Drives SessionCubit to `needsPartner` (signed in, named, unpaired) so
  /// SessionNavigator lands on the real PairingScreen via the real router.
  Future<void> pumpUnpaired(WidgetTester tester) async {
    await tester.pumpWidget(const TwogetherApp());

    authRepo.setUser(_user);
    profileRepo.setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();
  }

  testWidgets(
    'choose state has no back chevron but has a settings icon that opens '
    'Settings',
    (tester) async {
      await pumpUnpaired(tester);

      expect(find.byType(PairingScreen), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsNothing);

      final Finder settingsIcon = find.byIcon(Icons.settings_outlined);
      expect(settingsIcon, findsOneWidget);

      await tester.tap(settingsIcon);
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    },
  );
}
