import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/db/app_database.dart';
import 'package:oboje_app/core/db/converters.dart'
    show ListType, PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/home/presentation/screens/home_shell_screen.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/pairing/presentation/screens/pairing_screen.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/settings/presentation/screens/settings_screen.dart';

import '../../support/haptics_recorder.dart';

const AuthUser _user = AuthUser(id: 'test-user', email: 'test@oboje.test');

Partnership _solo() => Partnership(
  id: 'test-partnership',
  user1Id: 'test-user',
  inviteCode: 'K7M2QX',
  inviteExpiresAt: DateTime.now().toUtc().add(const Duration(hours: 5)),
  status: PartnershipStatus.pending,
  currency: 'EUR',
);

void main() {
  late FakePartnershipRepository partnerships;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    partnerships = getIt<PartnershipRepository>() as FakePartnershipRepository;
    (getIt<ProfileRepository>() as FakeProfileRepository).setProfile(
      const Profile(userId: 'test-user', displayName: 'Mia'),
    );
  });

  tearDown(() async {
    await stopBackgroundServices();
    await getIt.reset();
  });

  /// Signs the user in and lets the session settle.
  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(const ObojeApp());
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(_user);
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();
  }

  /// The partner's profile is not known locally here, so the toast waits
  /// out [PartnerJoinedAnnouncer.nameWait] and does not name them.
  Future<void> expectPartnerJoinedToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Your partner joined'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  }

  Future<void> finish(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('first run: a new user is shown their code, with no way back '
      'but "Continue on my own", which leads Home', (tester) async {
    await launch(tester);

    expect(find.byType(PairingScreen), findsOneWidget);
    expect(find.text('Invite your partner'), findsOneWidget);
    expect(find.text('TEST01'), findsOneWidget);
    expect(find.text('Share invite'), findsOneWidget);
    expect(find.text('I have a code'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_left), findsNothing);
    expect(find.byIcon(Icons.settings_outlined), findsNothing);

    await tester.tap(find.text('Continue on my own'));
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    expect(getIt<AppRouter>().current.name, isNot(PairingRoute.name));

    await finish(tester);
  });

  testWidgets('a returning solo user goes straight Home and is invited by a '
      'card that can be dismissed for good', (tester) async {
    partnerships.setCurrent(_solo());
    await launch(tester);

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    expect(find.byKey(const Key('homeInviteCard')), findsOneWidget);

    await tester.tap(find.byKey(const Key('homeInviteDismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('homeInviteCard')), findsNothing);

    await finish(tester);
  });

  testWidgets('the Home card opens the invite as a screen that can be left '
      'again', (tester) async {
    partnerships.setCurrent(_solo());
    await launch(tester);

    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(find.byType(PairingScreen), findsOneWidget);
    expect(find.text('K7M2QX'), findsOneWidget);
    expect(find.text('Continue on my own'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);

    await finish(tester);
  });

  testWidgets('Settings invites a solo user and opens the same screen', (
    tester,
  ) async {
    partnerships.setCurrent(_solo());
    await launch(tester);

    unawaited(getIt<AppRouter>().push(const SettingsRoute()));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.text('Invite your partner'));
    await tester.pumpAndSettle();
    expect(find.byType(PairingScreen), findsOneWidget);

    await finish(tester);
  });

  testWidgets('entering the partner\'s code joins their space', (tester) async {
    recordHaptics(tester);
    await launch(tester);

    await tester.tap(find.text('I have a code'));
    await tester.pumpAndSettle();
    expect(find.text('Connect'), findsOneWidget);
    await tester.tap(find.text('Show my code'));
    await tester.pumpAndSettle();
    expect(find.text('TEST01'), findsOneWidget);

    await tester.tap(find.text('I have a code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'abc234');
    await tester.pump();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    // Paired: no invite card.
    expect(find.byKey(const Key('homeInviteCard')), findsNothing);
    await expectPartnerJoinedToast(tester);

    await finish(tester);
  });

  Future<void> enterCode(WidgetTester tester) async {
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('I have a code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'abc234');
    await tester.pump();
    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
  }

  Future<void> addListToSoloSpace(WidgetTester tester) async {
    await tester.runAsync(
      () => getIt<AppDatabase>().listsDao.upsertList(
        ListsCompanion.insert(
          id: 'l1',
          partnershipId: 'test-partnership',
          createdBy: 'test-user',
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
          name: 'Groceries',
          type: ListType.simple,
          position: 0,
        ),
      ),
    );
  }

  testWidgets('a solo space with data asks whether to bring it along, and '
      'bringing it joins', (tester) async {
    partnerships.setCurrent(_solo());
    await launch(tester);
    await addListToSoloSpace(tester);

    await enterCode(tester);

    expect(
      find.text('Bring your lists, money and dates into the shared space?'),
      findsOneWidget,
    );
    expect(find.byType(HomeShellScreen), findsNothing);

    await tester.runAsync(() => tester.pump());
    await tester.tap(find.text('Bring it over'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    await expectPartnerJoinedToast(tester);

    await finish(tester);
  });

  testWidgets('starting fresh joins without bringing anything, and dismissing '
      'the question joins nothing', (tester) async {
    partnerships.setCurrent(_solo());
    await launch(tester);
    await addListToSoloSpace(tester);
    await enterCode(tester);

    // Tapping outside the dialog closes it: still entering, not joined.
    await tester.tapAt(const Offset(2, 2));
    await tester.pumpAndSettle();
    expect(find.text('Connect'), findsOneWidget);
    expect(find.byType(HomeShellScreen), findsNothing);

    await tester.tap(find.text('Connect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start fresh'));
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    await expectPartnerJoinedToast(tester);

    await finish(tester);
  });

  testWidgets('the partner joining while the invite is open leaves it and '
      'lands on the shared Home', (tester) async {
    partnerships.setCurrent(_solo());
    await launch(tester);
    await tester.tap(find.text('Invite'));
    await tester.pumpAndSettle();
    expect(find.byType(PairingScreen), findsOneWidget);

    partnerships.setCurrent(
      _solo().copyWith(
        status: PartnershipStatus.active,
        user2Id: 'partner',
        connectedAt: DateTime.now().toUtc(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PairingScreen), findsNothing);
    expect(find.byType(HomeShellScreen), findsOneWidget);
    expect(find.byKey(const Key('homeInviteCard')), findsNothing);
    await expectPartnerJoinedToast(tester);

    await finish(tester);
  });
}
