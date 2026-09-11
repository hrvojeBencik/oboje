import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/db/converters.dart' show PartnershipStatus;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/pairing/domain/entities/partnership.dart';
import 'package:twogether_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:twogether_app/features/profile/domain/entities/profile.dart';
import 'package:twogether_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:twogether_app/features/session/presentation/bloc/session_cubit.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets('tab shell shows all four tabs and navigates between them', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TwogetherApp());

    // Drive the session to `ready` with a signed-in, profiled, paired
    // user so `SessionNavigator` replaces the splash route with the
    // home shell — otherwise (fakes untouched, `start()` uncalled) the
    // cubit stays `loading` and navigates nowhere.
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(
      const AuthUser(id: 'test-user', email: 'test@twogether.test'),
    );
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
    (getIt<PartnershipRepository>() as FakePartnershipRepository).setCurrent(
      Partnership(
        id: 'p1',
        user1Id: 'test-user',
        user2Id: 'partner',
        inviteCode: 'TEST01',
        inviteExpiresAt: DateTime.utc(2026, 9, 12),
        status: PartnershipStatus.active,
        currency: 'EUR',
        connectedAt: DateTime.utc(2026, 9, 11),
      ),
    );
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsWidgets);
    expect(find.text('Lists'), findsWidgets);
    expect(find.text('Finance'), findsWidgets);
    expect(find.text('Calendar'), findsWidgets);

    await tester.tap(find.text('Lists').first);
    await tester.pumpAndSettle();

    expect(find.text('No lists yet'), findsOneWidget);
  });
}
