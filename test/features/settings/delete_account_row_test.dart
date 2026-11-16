import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:injectable/injectable.dart';
import 'package:twogether_app/core/di/injection.dart';
import 'package:twogether_app/core/l10n/app_localizations.dart';
import 'package:twogether_app/core/testing/fake_auth_repository.dart';
import 'package:twogether_app/core/theme/app_theme.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/settings/presentation/widgets/settings_delete_account_row.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() async {
    await configureDependencies(env: Environment.test);
    auth = getIt<AuthRepository>() as FakeAuthRepository;
    auth.setUser(FakeAuthRepository.defaultUser);
  });

  tearDown(() async {
    await getIt.reset();
  });

  Future<void> pumpRow(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SettingsDeleteAccountRow()),
      ),
    );
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
  }

  bool confirmEnabled(WidgetTester tester) =>
      tester
          .widget<InkWell>(
            find.ancestor(
              of: find.text('Delete my account'),
              matching: find.byType(InkWell),
            ),
          )
          .onTap !=
      null;

  testWidgets('the dialog says what is deleted and what the partner keeps', (
    tester,
  ) async {
    await pumpRow(tester);
    await openDialog(tester);

    expect(find.text('Delete your account?'), findsOneWidget);
    expect(
      find.textContaining('Your partner keeps everything'),
      findsOneWidget,
    );
    expect(find.textContaining('Oboje account'), findsOneWidget);
  });

  testWidgets('confirm stays disabled until DELETE is typed, then deletes', (
    tester,
  ) async {
    await pumpRow(tester);
    await openDialog(tester);

    expect(confirmEnabled(tester), isFalse);
    await tester.enterText(
      find.byKey(const Key('appConfirmPhraseField')),
      'delet',
    );
    await tester.pump();
    expect(confirmEnabled(tester), isFalse);

    await tester.enterText(
      find.byKey(const Key('appConfirmPhraseField')),
      'DELETE',
    );
    await tester.pump();
    expect(confirmEnabled(tester), isTrue);

    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();

    expect(auth.currentUser, isNull);
  });

  testWidgets('cancel keeps the account', (tester) async {
    await pumpRow(tester);
    await openDialog(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Delete your account?'), findsNothing);
    expect(auth.currentUser, isNotNull);
  });

  testWidgets('a server failure shows a message and keeps the account', (
    tester,
  ) async {
    auth.deleteFailure = const AccountDeletionFailure();
    await pumpRow(tester);
    await openDialog(tester);
    await tester.enterText(
      find.byKey(const Key('appConfirmPhraseField')),
      'DELETE',
    );
    await tester.pump();
    await tester.tap(find.text('Delete my account'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Nothing was deleted'), findsOneWidget);
    expect(auth.currentUser, isNotNull);
  });
}
