import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/db/converters.dart'
    show ListType, PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/plus/purchase_service.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/session/current_partnership.dart';
import 'package:oboje_app/core/sync/fake_remote_store.dart';
import 'package:oboje_app/core/sync/remote_store.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_partnership_repository.dart';
import 'package:oboje_app/core/testing/fake_profile_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/auth/presentation/widgets/oboje_logo_mark.dart';
import 'package:oboje_app/features/lists/domain/usecases/create_list_use_case.dart';
import 'package:oboje_app/features/pairing/domain/entities/partnership.dart';
import 'package:oboje_app/features/pairing/domain/repositories/partnership_repository.dart';
import 'package:oboje_app/features/plus/presentation/plus_gate.dart';
import 'package:oboje_app/features/profile/domain/entities/profile.dart';
import 'package:oboje_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';

/// A store with plans that must never be asked to sell to a guest.
class _Store implements PurchaseService {
  int calls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<List<PlusOffering>> offerings() async => const <PlusOffering>[
    PlusOffering(productId: PlusProducts.yearly, price: '€27.49'),
  ];

  @override
  Future<PurchaseOutcome> purchase(String productId) async {
    calls++;
    return PurchaseOutcome.success;
  }

  @override
  Future<PurchaseOutcome> restore() async {
    calls++;
    return PurchaseOutcome.success;
  }
}

/// The whole app, from the welcome screen, for someone without an account.
void main() {
  final List<(String, Map<String, Object?>)> events = [];

  setUp(() async {
    events.clear();
    Analytics.debugRecorder = (AnalyticsRecord r) =>
        events.add((r.type, r.props ?? const <String, Object?>{}));
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await stopBackgroundServices();
    await getIt.reset();
  });

  /// Drift answers on real async, so real waits alternate with pumps.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ObojeApp());
    getIt<SessionCubit>().start();
    await settle(tester);
  }

  Future<void> startGuest(WidgetTester tester) async {
    await launch(tester);
    await tester.tap(find.byKey(const Key('guestStartButton')));
    await settle(tester);
    await tester.tap(find.text('Skip for now'));
    await settle(tester);
  }

  /// Not awaited: Drift only answers while [settle] lets real time pass, and
  /// writing then watching takes more than one round. The app's name heads
  /// Home once there is something on it.
  Future<void> addList(WidgetTester tester) async {
    getIt<CreateListUseCase>()(name: 'Camping', type: ListType.simple).ignore();
    for (int i = 0; i < 10 && find.text('Oboje').evaluate().isEmpty; i++) {
      await settle(tester);
    }
  }

  Future<void> showLists(WidgetTester tester) async {
    await settle(tester);
    await tester.tap(find.text('Lists').last);
    await settle(tester);
    await settle(tester);
  }

  Future<void> tearDownTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  Map<String, Object?>? event(String name) =>
      events.where((e) => e.$1 == name).firstOrNull?.$2;

  testWidgets('the welcome screen starts the app without an account', (
    tester,
  ) async {
    await startGuest(tester);

    expect(getIt<CurrentPartnership>().isGuest, isTrue);
    expect(find.text('?'), findsNothing);
    expect(find.byType(ObojeLogoMark), findsOneWidget);
    expect(find.byKey(const Key('homeInviteCard')), findsOneWidget);
    expect((getIt<RemoteStore>() as FakeRemoteStore).calls, isEmpty);
    expect(event(AnalyticsEvent.guestStarted), isNotNull);

    // With something on it, Home opens with the app's name, not a person's.
    await addList(tester);
    expect(find.text('Oboje'), findsOneWidget);
    expect(find.text('?'), findsNothing);
    await tearDownTree(tester);
  });

  testWidgets('inviting from Home asks for an account first', (tester) async {
    await startGuest(tester);

    await tester.ensureVisible(find.text('Invite'));
    await tester.tap(find.text('Invite'));
    await settle(tester);

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.textContaining('to invite someone'), findsOneWidget);
    expect(event(AnalyticsEvent.guestAccountPrompted), {'source': 'invite'});
    await tearDownTree(tester);
  });

  testWidgets('buying Plus asks for an account and never reaches the store', (
    tester,
  ) async {
    await startGuest(tester);
    final _Store store = _Store();
    final BuildContext home = tester.element(find.text('Home').first);
    showPlusPaywall(home, purchaseService: store).ignore();
    await settle(tester);

    await tester.tap(find.byKey(const Key('plusStartTrialButton')));
    await settle(tester);

    expect(store.calls, 0);
    expect(find.textContaining('for Oboje Plus'), findsOneWidget);
    expect(event(AnalyticsEvent.guestAccountPrompted), {'source': 'plus'});
    await tearDownTree(tester);
  });

  testWidgets('Settings offers an account and deletes everything', (
    tester,
  ) async {
    await startGuest(tester);
    getIt<AppRouter>().push(const SettingsRoute()).ignore();
    await settle(tester);

    expect(find.text('No account yet'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
    expect(find.text('Delete account'), findsNothing);
    await tester.tap(find.byKey(const Key('settingsGuestAccount')));
    await settle(tester);
    expect(find.text('Create your account'), findsOneWidget);
    expect(event(AnalyticsEvent.guestAccountPrompted), {'source': 'settings'});

    await getIt<AppRouter>().maybePop();
    await settle(tester);
    await tester.tap(find.byKey(const Key('settingsGuestErase')));
    await settle(tester);
    await tester.tap(find.text('Delete'));
    await settle(tester);

    expect(getIt<SessionCubit>().state, isA<SessionSignedOut>());
    expect(find.byKey(const Key('guestStartButton')), findsOneWidget);
    expect(event(AnalyticsEvent.guestErased), isNotNull);
    await tearDownTree(tester);
  });

  group('signing in to an account that already has a space', () {
    Future<void> signIn(WidgetTester tester, {String? currency}) async {
      await startGuest(tester);
      await addList(tester);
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
          currency: currency ?? getIt<CurrentPartnership>().currency!,
          connectedAt: DateTime.utc(2026, 9, 11),
        ),
      );
      (getIt<AuthRepository>() as FakeAuthRepository).setUser(
        FakeAuthRepository.defaultUser,
      );
      await settle(tester);
    }

    testWidgets('asks, and adds the data', (tester) async {
      await signIn(tester);
      expect(find.text('Add what you entered on this phone?'), findsOneWidget);
      expect(find.byKey(const Key('guestDataMoneyStays')), findsNothing);

      await tester.tap(find.byKey(const Key('guestDataBring')));
      await settle(tester);

      expect(getIt<SessionCubit>().state, isA<SessionReady>());
      expect(getIt<CurrentPartnership>().isGuest, isFalse);
      await showLists(tester);
      expect(find.text('Camping'), findsWidgets);
      expect(event(AnalyticsEvent.guestConverted), {
        'account': 'existing',
        'data': 'brought',
      });
      await tearDownTree(tester);
    });

    testWidgets('Cancel returns to the guest space', (tester) async {
      await signIn(tester);
      await tester.tap(find.byKey(const Key('guestDataCancel')));
      await settle(tester);

      expect(getIt<CurrentPartnership>().isGuest, isTrue);
      expect(find.text('Add what you entered on this phone?'), findsNothing);
      await tearDownTree(tester);
    });

    testWidgets('deletes it only after a confirmation', (tester) async {
      await signIn(tester);
      await tester.tap(find.byKey(const Key('guestDataLeave')));
      await settle(tester);
      await tester.tap(find.text('Cancel').last);
      await settle(tester);
      expect(getIt<SessionCubit>().state, isA<SessionGuestData>());

      await tester.tap(find.byKey(const Key('guestDataLeave')));
      await settle(tester);
      await tester.tap(find.text('Delete'));
      await settle(tester);

      expect(getIt<SessionCubit>().state, isA<SessionReady>());
      // The account's space is empty, so its first steps are offered.
      await tester.tap(find.text('Skip for now'));
      await showLists(tester);
      expect(find.text('Camping'), findsNothing);
      expect(event(AnalyticsEvent.guestConverted), {
        'account': 'existing',
        'data': 'left',
      });
      await tearDownTree(tester);
    });
  });
}
