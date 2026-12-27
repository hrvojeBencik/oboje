import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/app.dart';
import 'package:oboje_app/core/analytics/analytics.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/router/app_router.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/testing/test_services.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_cubit.dart';
import 'package:oboje_app/features/session/presentation/bloc/session_state.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';

/// The welcome screen in the whole app, for someone signed out.
void main() {
  final List<String> events = [];

  setUp(() async {
    events.clear();
    Analytics.debugRecorder = (AnalyticsRecord r) => events.add(r.type);
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    Analytics.debugRecorder = null;
    await stopBackgroundServices();
    await getIt.reset();
  });

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> launch(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..localeTestValue = locale
      ..localesTestValue = [locale];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(const ObojeApp());
    getIt<SessionCubit>().start();
    await settle(tester);
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('welcomeSignInButton')));
    await settle(tester);
  }

  Future<void> tearDownTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
    await stopBackgroundServices();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('shows one filled button and a quiet sign-in', (tester) async {
    await launch(tester);
    final List<AppButton> buttons = tester
        .widgetList<AppButton>(find.byType(AppButton))
        .toList();
    expect(buttons.map((b) => b.variant), [
      AppButtonVariant.primary,
      AppButtonVariant.ghost,
    ]);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.textContaining('By continuing'), findsOneWidget);
    await tearDownTree(tester);
  });

  testWidgets('only signing in is offered while unsynced changes wait', (
    tester,
  ) async {
    await launch(tester);
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    getIt<SessionCubit>().emit(
      const SessionState.signedOut(canStartGuest: false),
    );
    await settle(tester);
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).variant,
      AppButtonVariant.primary,
    );
    expect(find.text('Sign in'), findsOneWidget);
    await tearDownTree(tester);
  });

  testWidgets('signing in from the sheet leaves both behind', (tester) async {
    await launch(tester);
    await openSheet(tester);
    expect(find.text('Create account or sign in'), findsOneWidget);
    expect(events, contains(AnalyticsEvent.authOptionsOpened));

    await tester.tap(find.text('Continue with Google'));
    await settle(tester);

    expect(events, contains(AnalyticsEvent.authSucceeded));
    expect(find.text('Continue with Google'), findsNothing);
    expect(getIt<AppRouter>().stack.first.name, isNot(WelcomeRoute.name));
    await tearDownTree(tester);
  });

  testWidgets('a failed sign-in is explained in the sheet', (tester) async {
    await launch(tester);
    await openSheet(tester);
    (getIt<AuthRepository>() as FakeAuthRepository).signInFailure =
        const AuthFailure('Google is not available');

    await tester.tap(find.text('Continue with Google'));
    await settle(tester);

    expect(find.byKey(const Key('signInError')), findsOneWidget);
    expect(find.text('Google is not available'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tearDownTree(tester);
  });

  testWidgets('email closes the sheet and opens its screen', (tester) async {
    await launch(tester);
    await openSheet(tester);
    await tester.tap(find.text('Continue with email'));
    await settle(tester);

    expect(getIt<AppRouter>().current.name, EmailAuthRoute.name);
    expect(find.byKey(const Key('appSheetGrabber')), findsNothing);
    await tearDownTree(tester);
  });

  for (final String language in [
    'en',
    'hr',
    'de',
    'fr',
    'es',
    'it',
    'pt',
    'tr',
  ]) {
    testWidgets('fits a small phone with large text ($language)', (
      tester,
    ) async {
      await launch(
        tester,
        size: const Size(320, 568),
        textScale: 1.6,
        locale: Locale(language),
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const Key('guestStartButton')));
      await tearDownTree(tester);
    });
  }
}
