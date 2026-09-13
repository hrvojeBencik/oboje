import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/notifications/notification_gateway.dart';
import 'package:twogether_app/core/notifications/notification_tap_router.dart';
import 'package:twogether_app/core/router/app_router.dart';
import 'package:twogether_app/core/router/root_navigator.dart';
import 'package:twogether_app/core/session/current_partnership.dart';
import 'package:twogether_app/core/testing/fake_notification_gateway.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/calendar/domain/entities/event.dart';
import 'package:twogether_app/features/calendar/domain/repositories/events_repository.dart';

/// A minimal two-route stack (Calendar -> EventDetail) so
/// `NotificationTapRouter`'s real `context.router.push(EventDetailRoute(...))`
/// can be exercised without booting all of `AppRouter`'s splash/session/shell
/// routes — mirrors `_TestRouter` in
/// `../../features/finance/presentation/screens/finance_funds_navigation_test.dart`.
///
/// Built with [RootNavigator.navigatorKey] itself (not a key of its own):
/// [NotificationTapRouter] resolves its `BuildContext` via
/// `RootNavigator.overlayContext`, which reads from that specific key.
class _TestRouter extends RootStackRouter {
  _TestRouter({required GlobalKey<NavigatorState> navigatorKey})
    : super(navigatorKey: navigatorKey);

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: CalendarRoute.page, initial: true),
    AutoRoute(page: EventDetailRoute.page),
  ];
}

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
    getIt<CurrentPartnership>().set(
      partnershipId: 'p1',
      userId: 'u1',
      partnerId: 'u2',
      currency: 'EUR',
      user1Id: 'u1',
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<String> seedEvent(WidgetTester tester) async {
    final EventsRepository repository = getIt<EventsRepository>();
    late Event event;
    await tester.runAsync(() async {
      event = await repository.addEvent(
        title: 'Anniversary dinner',
        startsAt: DateTime.now().add(const Duration(days: 12)),
      );
    });
    return event.id;
  }

  Future<_TestRouter> pumpApp(WidgetTester tester) async {
    final _TestRouter router = _TestRouter(
      navigatorKey: getIt<RootNavigator>().navigatorKey,
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router.config(),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets(
    'a tap while the app is running pushes EventDetailRoute for its payload',
    (tester) async {
      final String eventId = await seedEvent(tester);
      await pumpApp(tester);

      getIt<NotificationTapRouter>().start();
      final FakeNotificationGateway gateway =
          getIt<NotificationGateway>() as FakeNotificationGateway;
      gateway.simulateTap(eventId);
      await tester.pumpAndSettle();

      expect(find.text('Show countdown on Home'), findsOneWidget);

      await disposeTree(tester);
    },
  );

  testWidgets(
    'a tap that arrives before the first frame is still routed once the '
    "app's rendered (e.g. a cold-start launch payload)",
    (tester) async {
      final String eventId = await seedEvent(tester);

      // Subscribe and tap *before* the first frame — `overlayContext` is
      // still null at this point, exercising the `addPostFrameCallback`
      // fallback in `NotificationTapRouter._onTap`.
      getIt<NotificationTapRouter>().start();
      final FakeNotificationGateway gateway =
          getIt<NotificationGateway>() as FakeNotificationGateway;
      gateway.simulateTap(eventId);

      await pumpApp(tester);
      // The `addPostFrameCallback` fallback fires after the *next* frame
      // following the one that attaches `RootNavigator.navigatorKey`; if
      // the tap's microtask ran mid-way through `pumpApp`'s own first
      // frame, that registration lands too late for `pumpAndSettle` to
      // have already drawn it. One more explicit frame covers it.
      await tester.pumpAndSettle();

      expect(find.text('Show countdown on Home'), findsOneWidget);

      await disposeTree(tester);
    },
  );
}
