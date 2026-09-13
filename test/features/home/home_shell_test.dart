import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/db/converters.dart' show PartnershipStatus;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/testing/test_services.dart';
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
    // Driving SessionCubit to `ready` (below) starts SyncEngine's
    // periodic poll timer among other background services; nothing else
    // stops them once the widget tree is torn down, so they'd otherwise
    // leak past this test and trip flutter_test's pending-timer check.
    await stopBackgroundServices();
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

    // Disposing ListsScreen's BlocProvider cancels ListsCubit's drift
    // stream subscription, which schedules drift's own real `Timer.run` to
    // keep the query cache alive a beat longer (see the comment at
    // `StreamQueryStore.markAsClosed`). The test framework disposes the
    // tree itself once the test body returns, but only pumps with no
    // explicit duration afterwards, which never calls `elapse()` and so
    // never fires that timer — tripping its own end-of-test "no pending
    // timers" check. Disposing (and pumping a real duration) ourselves
    // here, as the last thing the test body does, fires it while we're
    // still in control, so there's nothing left for that automatic
    // disposal to trip on.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));

    // Reaching `ready` above started SyncEngine's periodic poll timer
    // (among other background services) — a real, non-widget `Timer`
    // that the widget-tree disposal just above never touches. flutter_test
    // checks for pending timers immediately after this test body returns
    // (before `tearDown` runs), so it must be stopped here rather than in
    // `tearDown`.
    await stopBackgroundServices();

    // `SyncEngine.stop()` / `AttachmentUploader.stop()` cancel their
    // `AttachmentsDao.watchPending` / `OutboxDao.watchPendingCount` drift
    // "watch" query subscriptions without awaiting the cancellation (see
    // the comment on `SyncEngine.stop`: awaiting it deadlocks here, since
    // completing it needs `StreamQueryStore.markAsClosed`'s own
    // zero-duration cleanup `Timer` to fire, and nothing advances fake
    // time while a plain `await` is blocked on it). That leaves the same
    // kind of leftover cleanup `Timer` the `ListsScreen` disposal above
    // already accounts for — one more real-duration pump fires it while
    // we're still in control, so there's nothing left for flutter_test's
    // own pending-timer check to trip on.
    await tester.pump(const Duration(milliseconds: 1));
  });
}
