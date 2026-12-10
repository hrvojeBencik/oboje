import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/db/converters.dart'
    show ListType, PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/util/clock.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/lists/domain/repositories/lists_repository.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    // See `home_shell_test.dart` for why background services must be
    // stopped before the widget tree teardown's pending-timer check runs.
    await stopBackgroundServices();
    await getIt.reset();
  });

  // `pumpAndSettle` would wait forever once real background services are
  // running (`SessionCubit.start()` below starts `SyncEngine`, whose
  // periodic poll/outbox-drain timers keep scheduling frames — see
  // `home_shell_test.dart`'s teardown comments on those same real
  // `Timer`s): it never sees zero pending frames, so it never returns.
  // A bounded number of fixed-duration pumps settles ordinary widget
  // transitions (tab switches, `BlocBuilder` reactions) without that
  // risk.
  Future<void> pumpBounded(WidgetTester tester, {int times = 20}) async {
    for (var i = 0; i < times; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets(
    'tapping "See all" on the Active lists strip switches to the Lists tab',
    (WidgetTester tester) async {
      // Seeded once, for real, before the first pump: `createList` does
      // real async work (a Drift/sqlite3 FFI round trip) that never
      // resolves under the fake-async zone `testWidgets` runs in unless
      // it runs for real via `runAsync`, and `CurrentPartnership` must be
      // set for `ListsRepository` to scope the write — set it directly
      // here rather than waiting on `SessionCubit` to reach `ready`
      // first, matching the partnership set up for the fakes below.
      await tester.runAsync(() async {
        getIt<CurrentPartnership>().set(
          partnershipId: 'p1',
          userId: 'test-user',
          partnerId: 'partner',
          currency: 'EUR',
          user1Id: 'test-user',
        );
        await getIt<ListsRepository>().createList(
          name: 'Groceries',
          type: ListType.simple,
        );
        getIt<CurrentPartnership>().clear();
      });

      await tester.pumpWidget(const ObojeApp());

      (getIt<AuthRepository>() as FakeAuthRepository).setUser(
        const AuthUser(id: 'test-user', email: 'test@oboje.test'),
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
      await pumpBounded(tester);

      // Before switching tabs, "Lists" only appears once: the bottom-tab
      // label. The Lists screen's own header isn't built yet.
      expect(find.text('Lists'), findsOneWidget);
      expect(find.text('See all'), findsOneWidget);

      await tester.tap(find.text('See all'));
      await pumpBounded(tester);

      // Once active, the Lists tab is showing both its tab label and its
      // screen header ("Lists"), plus the seeded list.
      expect(find.text('Lists'), findsNWidgets(2));
      expect(find.text('Groceries'), findsOneWidget);

      // See `home_shell_test.dart` for why the tree and background
      // services are torn down explicitly here, before the test body
      // returns.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await stopBackgroundServices();
      await tester.pump(const Duration(milliseconds: 1));
    },
  );

  testWidgets(
    'picking a day on Calendar then tapping the center + FAB -> Event '
    'opens AddEventSheet on that picked day',
    (WidgetTester tester) async {
      final DateTime fixedNow = DateTime(2026, 5, 10, 10, 15);
      getIt
        ..unregister<Clock>()
        ..registerSingleton<Clock>(FixedClock(fixedNow));

      await tester.pumpWidget(const ObojeApp());

      (getIt<AuthRepository>() as FakeAuthRepository).setUser(
        const AuthUser(id: 'test-user', email: 'test@oboje.test'),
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
      await pumpBounded(tester);

      // Switch to Calendar tab.
      await tester.tap(find.text('Calendar'));
      await pumpBounded(tester);

      // Pick a day two days ahead (May 12) on the month grid.
      await tester.tap(find.text('Month'));
      await pumpBounded(tester);
      await tester.tap(find.byKey(const Key('weekStripDay-2026-5-12')));
      await pumpBounded(tester);

      // Tap the bottom tab bar's center "+" FAB -> Event.
      await tester.tap(find.bySemanticsLabel('Add'));
      await pumpBounded(tester);
      await tester.tap(find.text('Event'));
      await pumpBounded(tester);

      // AddEventSheet must open on Tue 12 May, not Today.
      final Text whenText = tester.widget<Text>(
        find.descendant(
          of: find.byKey(const Key('event-when-line')),
          matching: find.byType(Text),
        ),
      );
      expect(whenText.data, startsWith('Tue 12 May'));

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
      await stopBackgroundServices();
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
