import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';

Partnership _partnership({String currency = 'EUR'}) => Partnership(
  id: 'p1',
  user1Id: 'test-user',
  user2Id: 'partner',
  inviteCode: 'TEST01',
  inviteExpiresAt: DateTime.utc(2026, 9, 12),
  status: PartnershipStatus.active,
  currency: currency,
  connectedAt: DateTime.utc(2026, 9, 11),
);

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await stopBackgroundServices();
    await getIt.reset();
  });

  // Issue #3: a cold start from the widget opens the list, then the
  // session refreshes from the server (a new `ready` with a fresher
  // partnership) and must not throw the list away.
  testWidgets('a refreshed ready session keeps the screen on top of Home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ObojeApp());
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(
      const AuthUser(id: 'test-user', email: 'test@oboje.test'),
    );
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    final FakePartnershipRepository partnerships =
        getIt<PartnershipRepository>() as FakePartnershipRepository;
    partnerships.setCurrent(_partnership());
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    final AppRouter router = getIt<AppRouter>();
    expect(router.current.name, HomeShellRoute.name);

    unawaited(router.push(const SettingsRoute()));
    await tester.pumpAndSettle();
    expect(router.current.name, SettingsRoute.name);

    partnerships.setCurrent(_partnership(currency: 'USD'));
    await tester.pumpAndSettle();

    expect(router.current.name, SettingsRoute.name);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('the partner deleting their account keeps the user in the '
      'space, on Home, with a one-time message', (WidgetTester tester) async {
    await tester.pumpWidget(const ObojeApp());
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(
      const AuthUser(id: 'test-user', email: 'test@oboje.test'),
    );
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    final FakePartnershipRepository partnerships =
        getIt<PartnershipRepository>() as FakePartnershipRepository;
    partnerships.setCurrent(_partnership());
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    final AppRouter router = getIt<AppRouter>();
    expect(router.current.name, HomeShellRoute.name);

    partnerships.setCurrent(
      Partnership(
        id: 'p1',
        user1Id: 'test-user',
        inviteCode: 'N3W0DE',
        inviteExpiresAt: DateTime.utc(2026, 12, 13),
        status: PartnershipStatus.pending,
        currency: 'EUR',
      ),
    );
    await tester.pump();
    // The announcer reads the mirrored profile from the real database.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(router.current.name, HomeShellRoute.name);
    expect(
      find.text(
        'Your partner deleted their account. Your lists, money and dates are '
        'still here.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  });
}
