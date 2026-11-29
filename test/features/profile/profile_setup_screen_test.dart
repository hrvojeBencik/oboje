import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:oboje_app/core/di/injection.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/testing/fake_auth_repository.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/auth/domain/entities/auth_user.dart';
import 'package:oboje_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oboje_app/features/profile/presentation/screens/profile_setup_screen.dart';

void main() {
  setUp(() async {
    await configureDependencies(env: Environment.test);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpScreen(WidgetTester tester, {String? providerPhoto}) async {
    (getIt<AuthRepository>() as FakeAuthRepository).setUser(
      AuthUser(id: 'u', email: 'a@b.c', avatarUrl: providerPhoto),
    );
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProfileSetupScreen(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers an optional photo above the name', (tester) async {
    await pumpScreen(tester);

    expect(find.text('Add photo'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profilePhotoControl')));
    await tester.pumpAndSettle();

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from library'), findsOneWidget);
    expect(find.text('Remove photo'), findsNothing);
  });

  testWidgets('preselects the provider photo, which can be removed', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      providerPhoto: 'https://lh3.googleusercontent.com/a/x=s512-c',
    );

    expect(find.text('Change photo'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profilePhotoControl')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove photo'));
    await tester.pumpAndSettle();

    expect(find.text('Add photo'), findsOneWidget);
    expect(find.text('Change photo'), findsNothing);
  });
}
