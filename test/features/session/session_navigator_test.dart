import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/auth/presentation/screens/welcome_screen.dart';
import 'package:oboje_app/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/profile/presentation/screens/profile_setup_screen.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/features/splash/presentation/screens/splash_screen.dart';

const AuthUser _user = AuthUser(id: 'test-user', email: 'test@oboje.test');

/// [ProfileRepository] whose [watchMine] never emits until [emit] is
/// called — unlike [FakeProfileRepository], which always yields its
/// current value (even `null`) as soon as it's listened to. Used to
/// simulate a remote read that hangs (e.g. a DNS outage) rather than one
/// that answers quickly with "no profile yet".
class _HangingProfileRepository implements ProfileRepository {
  Profile? _profile;
  final StreamController<Profile?> _controller =
      StreamController<Profile?>.broadcast();

  void emit(Profile? profile) {
    _profile = profile;
    _controller.add(profile);
  }

  @override
  Stream<Profile?> watchMine() => _controller.stream;

  @override
  Future<Profile?> getMine() async => _profile;

  @override
  Future<void> updateDisplayName(String name) async {}

  @override
  Future<Profile?> getPartner(String partnershipId) async => null;

  @override
  Stream<Profile?> watchUser(String userId) => const Stream<Profile?>.empty();
}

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
    await tester.pumpWidget(const ObojeApp());

    authRepo.setUser(null);
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('a session that settled before the app first built still '
      'leaves Splash', (tester) async {
    authRepo.setUser(_user);
    profileRepo.setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    getIt<SessionCubit>().start();
    // Let the session settle completely before the app is mounted, as a
    // fast launch with local data can: no state change is left for the
    // navigator's listener to see.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    expect(getIt<SessionCubit>().state, isA<SessionNeedsPartner>());

    await tester.pumpWidget(const ObojeApp());
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsOneWidget);
  });

  testWidgets('signed-in user without a display name sees Profile setup', (
    tester,
  ) async {
    await tester.pumpWidget(const ObojeApp());

    authRepo.setUser(_user);
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(ProfileSetupScreen), findsOneWidget);
  });

  testWidgets('signed-in user with a name but no partnership sees Pairing', (
    tester,
  ) async {
    await tester.pumpWidget(const ObojeApp());

    authRepo.setUser(_user);
    profileRepo.setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsOneWidget);
  });

  testWidgets(
    'signed-in user with no local data and a hanging profile read stays on '
    'Splash and goes offline, then advances once the read finally answers',
    (tester) async {
      final Duration originalRemoteTimeout = SessionCubit.remoteTimeout;
      SessionCubit.remoteTimeout = const Duration(milliseconds: 30);
      addTearDown(() => SessionCubit.remoteTimeout = originalRemoteTimeout);

      final _HangingProfileRepository hanging = _HangingProfileRepository();
      getIt.unregister<ProfileRepository>();
      getIt.registerLazySingleton<ProfileRepository>(() => hanging);

      await tester.pumpWidget(const ObojeApp());

      authRepo.setUser(_user);
      getIt<SessionCubit>().start();
      // Settles once `remoteTimeout` (virtualized by flutter_test's fake
      // clock, so this doesn't really wait 30ms of wall time) elapses with
      // nothing mirrored locally and no remote answer.
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(getIt<SessionCubit>().state, const SessionState.offline(_user));

      // The read finally answers: this must cancel the retry loop
      // `SessionCubit` started (otherwise its pending `Timer` trips
      // flutter_test's "pending timer" check at the end of this test) and
      // advance past Splash.
      hanging.emit(const Profile(userId: 'test-user', displayName: 'Mia'));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(PairingScreen), findsOneWidget);
    },
  );
}
