import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/config/app_config.dart';
import 'package:oboje_app/core/db/converters.dart' show PartnershipStatus;
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/notifications/notification_gateway.dart';
import 'package:oboje_app/core/notifications/notification_tap_router.dart';
import 'package:oboje_app/core/prefs/hint_store.dart';
import 'package:oboje_app/core/prefs/last_seen_version_store.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/fake_notification_gateway.dart';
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
import 'package:oboje_app/features/receipts/domain/warranty_notification.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';

import '../../support/plus_test_support.dart';

/// Notification taps in the whole app. Which link opens what is covered by
/// `test/features/push/push_tap_routing_test.dart`.
void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    await getIt<HintStore>().claim(FirstRunGate.keyFor('test-user'));
    await getIt<HintStore>().claim(PushCoordinator.primerKey);
    await getIt<LastSeenVersionStore>().write(AppConfig.appVersion);
  });

  tearDown(() async {
    await stopBackgroundServices();
    await getIt.reset();
  });

  void signIn() {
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
  }

  void tap(String payload) =>
      (getIt<NotificationGateway>() as FakeNotificationGateway).simulateTap(
        payload,
      );

  int? activeTab() => getIt<AppRouter>()
      .innerRouterOf<TabsRouter>(HomeShellRoute.name)
      ?.activeIndex;

  Future<void> teardownTree(WidgetTester tester) async {
    unawaited(getIt<NotificationTapRouter>().stop());
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  String top() => getIt<AppRouter>().current.name;

  testWidgets('acts at once, also with another screen on top of Home', (
    tester,
  ) async {
    getIt<NotificationTapRouter>().start();
    await tester.pumpWidget(const ObojeApp());
    signIn();
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();
    unawaited(getIt<AppRouter>().push(const SettingsRoute()));
    await tester.pumpAndSettle();
    expect(top(), SettingsRoute.name);

    tap('oboje://calendar');
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 500));
    expect(top(), isNot(SettingsRoute.name));
    expect(activeTab(), 3);

    await teardownTree(tester);
  });

  testWidgets('a tap that cold-starts the app waits for Home', (tester) async {
    getIt<NotificationTapRouter>().start();
    tap('oboje://calendar');
    await tester.pumpWidget(const ObojeApp());
    signIn();
    getIt<SessionCubit>().start();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 500));
    expect(activeTab(), 3);

    await teardownTree(tester);
  });

  testWidgets('a leftover reminder tapped while signed out opens nothing', (
    tester,
  ) async {
    getIt<NotificationTapRouter>().start();
    await tester.pumpWidget(const ObojeApp());
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(null);
    getIt<SessionCubit>().start();
    // The welcome screen never settles: it has a looping animation.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    final String before = top();
    expect(before, isNot(HomeShellRoute.name));

    tap('event-1');
    await tester.pump(const Duration(seconds: 1));
    expect(top(), before);

    await teardownTree(tester);
  });

  testWidgets(
    'warranty reminder tap tracks warranty.reminder_opened and opens Receipts',
    (tester) async {
      final List<AnalyticsRecord> events = <AnalyticsRecord>[];
      Analytics.debugRecorder = events.add;
      addTearDown(() => Analytics.debugRecorder = null);
      usePlus(plus: true);

      getIt<NotificationTapRouter>().start();
      await tester.pumpWidget(const ObojeApp());
      signIn();
      getIt<SessionCubit>().start();
      await tester.pumpAndSettle();

      tap(warrantyNotificationPayload('tx-warranty-1'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 500));

      expect(top(), ReceiptsRoute.name);
      expect(
        events.where((e) => e.type == AnalyticsEvent.warrantyReminderOpened),
        hasLength(1),
      );
      expect(
        events.where(
          (e) =>
              e.type == AnalyticsEvent.notificationOpened &&
              e.props?['kind'] == 'warranty',
        ),
        hasLength(1),
      );
      expect(
        events.where(
          (e) =>
              e.type == AnalyticsEvent.receiptsOpened &&
              e.props?['source'] == 'notification',
        ),
        hasLength(1),
      );

      await teardownTree(tester);
    },
  );
}
