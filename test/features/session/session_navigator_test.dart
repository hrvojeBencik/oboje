import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/testing/test_services.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/auth/presentation/screens/welcome_screen.dart';
import 'package:twogether_app/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:twogether_app/features/profile/domain/entities/profile.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/profile/presentation/screens/profile_setup_screen.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart';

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
    // None of the scenarios in this file reach `SessionState.ready`, but
    // stop unconditionally (it's a no-op when nothing was started) so a
    // future test added here that does reach `ready` doesn't leak
    // SyncEngine's poll timer past the test.
    await stopBackgroundServices();
    await getIt.reset();
  });

  testWidgets('signed-out user sees the Welcome screen', (tester) async {
    await tester.pumpWidget(const TwogetherApp());

    authRepo.setUser(null);
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('signed-in user without a display name sees Profile setup', (
    tester,
  ) async {
    await tester.pumpWidget(const TwogetherApp());

    authRepo.setUser(_user);
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSetupScreen), findsOneWidget);
  });

  testWidgets('signed-in user with a name but no partnership sees Pairing', (
    tester,
  ) async {
    await tester.pumpWidget(const TwogetherApp());

    authRepo.setUser(_user);
    profileRepo.setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsOneWidget);
  });
}
