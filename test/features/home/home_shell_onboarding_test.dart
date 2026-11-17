import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/app.dart';
import 'package:twogether_app/core/db/converters.dart' show PartnershipStatus;
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/prefs/hint_store.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/testing/fake_partnership_repository.dart';
import 'package:twogether_app/core/testing/fake_profile_repository.dart';
import 'package:twogether_app/core/testing/test_services.dart';
import 'package:twogether_app/features/auth/domain/entities/auth_user.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/lists/domain/entities/shopping_list.dart';
import 'package:twogether_app/features/lists/domain/usecases/watch_lists_use_case.dart';
import 'package:twogether_app/features/onboarding/domain/first_run_gate.dart';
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
    await stopBackgroundServices();
    await getIt.reset();
  });

  Future<void> pairAndStart(WidgetTester tester) async {
    await tester.pumpWidget(const TwogetherApp());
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
  }

  /// Drift answers on real async; alternate real waits with pumps so the
  /// gate's reads and the route push can complete.
  Future<void> settleReal(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> teardownTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('first run after pairing shows onboarding once; skip lands on '
      'Home and the flag persists', (tester) async {
    await pairAndStart(tester);
    // Let the gate's Drift reads resolve.
    await settleReal(tester);

    expect(find.text("Let's set up your space"), findsOneWidget);

    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.text("Let's set up your space"), findsNothing);
    expect(find.text('Home'), findsWidgets);
    expect(
      (getIt<HintStore>() as MemoryHintStore).seen,
      contains(FirstRunGate.keyFor('test-user')),
    );
    expect(
      await tester.runAsync(() => getIt<FirstRunGate>().shouldShow()),
      isFalse,
    );

    await teardownTree(tester);
  });

  testWidgets('"Start a shopping list" creates a simple list named Shopping '
      'and opens it', (tester) async {
    await pairAndStart(tester);
    await settleReal(tester);

    await tester.tap(find.text('Start a shopping list'));
    await tester.pumpAndSettle();
    await settleReal(tester);

    final List<ShoppingList> lists = await tester.runAsync(
      () => getIt<WatchListsUseCase>()().first,
    ) as List<ShoppingList>;
    expect(lists.map((ShoppingList l) => l.name), ['Shopping']);
    expect(lists.single.totalCount, 0);
    expect(find.text("Let's set up your space"), findsNothing);
    expect(find.text('Shopping'), findsWidgets);

    await teardownTree(tester);
  });
}
