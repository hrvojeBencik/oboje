import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/prefs/last_seen_version_store.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_last_seen_version_store.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/onboarding/domain/first_run_gate.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/push/data/push_coordinator.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/whats_new/domain/whats_new_gate.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    // Simulate running version 1.1.0 for these tests without touching AppConfig.
    getIt.unregister<WhatsNewGate>();
    getIt.registerFactory<WhatsNewGate>(
      () => WhatsNewGate(
        getIt<LastSeenVersionStore>(),
        getIt<HintStore>(),
        getIt<CurrentPartnership>(),
        currentVersion: '1.1.0',
      ),
    );
  });

  tearDown(() async {
    await stopBackgroundServices();
    await getIt.reset();
  });

  Future<void> pairAndStart(WidgetTester tester) async {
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
    await tester.pumpAndSettle();
  }

  Future<void> settleReal(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  Future<void> teardownTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets(
    'upgraded 1.0.x user sees What\'s new sheet over Home and records 1.1.0',
    (WidgetTester tester) async {
      // Simulate a returning 1.0.x user: onboarding & push primer were already
      // handled in 1.0.x, while LastSeenVersionStore was never written.
      await getIt<HintStore>().claim(FirstRunGate.keyFor('test-user'));
      await getIt<HintStore>().claim(PushCoordinator.primerKey);

      await pairAndStart(tester);
      await settleReal(tester);

      expect(find.text("What's new in 1.1.0"), findsOneWidget);
      expect(
        (getIt<LastSeenVersionStore>() as FakeLastSeenVersionStore).saved,
        '1.1.0',
      );

      await tester.tap(find.byKey(const Key('whatsNewContinue')));
      await tester.pumpAndSettle();

      expect(find.text("What's new in 1.1.0"), findsNothing);
      expect(find.text('Home'), findsWidgets);

      await teardownTree(tester);
    },
  );

  testWidgets(
    'fresh install skips What\'s new after onboarding and records 1.1.0 silently',
    (WidgetTester tester) async {
      await pairAndStart(tester);
      await settleReal(tester);

      // Fresh install sees onboarding first.
      expect(find.text("Let's set up your space"), findsOneWidget);

      // Skip onboarding -> lands on Home without What's new.
      await tester.tap(find.text('Skip for now'));
      await tester.pumpAndSettle();
      await settleReal(tester);

      // Dismiss push primer if shown (paired user on first run).
      if (find.byKey(const Key('pushPrimerDecline')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('pushPrimerDecline')));
        await tester.pumpAndSettle();
      }

      expect(find.text("What's new in 1.1.0"), findsNothing);
      expect(
        (getIt<LastSeenVersionStore>() as FakeLastSeenVersionStore).saved,
        '1.1.0',
      );

      await teardownTree(tester);
    },
  );

  testWidgets(
    'a new install whose onboarding is interrupted is not taken for an update',
    (WidgetTester tester) async {
      await pairAndStart(tester);
      await settleReal(tester);
      // Onboarding is open and never finished: the version is recorded.
      expect(find.text("Let's set up your space"), findsOneWidget);
      expect(
        (getIt<LastSeenVersionStore>() as FakeLastSeenVersionStore).saved,
        '1.1.0',
      );
      expect(await getIt<WhatsNewGate>().pendingRelease(), isNull);

      await teardownTree(tester);
    },
  );
}
