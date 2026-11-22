import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/auth/domain/usecases/send_password_reset_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:oboje_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart';
import 'package:oboje_app/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:oboje_app/features/auth/presentation/widgets/email_auth_form.dart';
import 'package:oboje_app/shared/widgets/app_button.dart';

class _MockSignInWithApple extends Mock implements SignInWithAppleUseCase {}

class _MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class _MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class _MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class _MockSendPasswordReset extends Mock implements SendPasswordResetUseCase {}

class _MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late AuthCubit cubit;

  setUp(() {
    cubit = AuthCubit(
      _MockSignInWithApple(),
      _MockSignInWithGoogle(),
      _MockSignInWithEmail(),
      _MockSignUpWithEmail(),
      _MockSendPasswordReset(),
      _MockSignOut(),
    );
  });

  tearDown(() => cubit.close());

  Future<void> pumpForm(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          resizeToAvoidBottomInset: true,
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: BlocProvider<AuthCubit>.value(
              value: cubit,
              child: const EmailAuthForm(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'primary button sits inside a scrollable ancestor on a small screen',
    (WidgetTester tester) async {
      final Size originalSize = tester.view.physicalSize;
      final double originalRatio = tester.view.devicePixelRatio;
      tester.view.physicalSize = const Size(393 * 3, 600 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(() {
        tester.view.physicalSize = originalSize;
        tester.view.devicePixelRatio = originalRatio;
        tester.view.reset();
      });

      await pumpForm(tester);

      expect(
        find.ancestor(
          of: find.byType(AppButton),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'email field disables capitalization, autocorrect and suggestions',
    (WidgetTester tester) async {
      await pumpForm(tester);

      final TextField emailField = tester.widget<TextField>(
        find.byType(TextField).first,
      );

      expect(emailField.textCapitalization, TextCapitalization.none);
      expect(emailField.autocorrect, isFalse);
      expect(emailField.enableSuggestions, isFalse);
      expect(emailField.keyboardType, TextInputType.emailAddress);
      expect(emailField.textInputAction, TextInputAction.next);
    },
  );

  testWidgets('password field submits via the done action', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester);

    final TextField passwordField = tester.widget<TextField>(
      find.byType(TextField).last,
    );

    expect(passwordField.textInputAction, TextInputAction.done);
    expect(passwordField.obscureText, isTrue);
  });

  testWidgets('the eye shows and hides the password', (
    WidgetTester tester,
  ) async {
    await pumpForm(tester);
    TextField password() =>
        tester.widget<TextField>(find.byType(TextField).at(1));

    expect(password().obscureText, isTrue);
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);

    await tester.tap(find.byKey(const Key('passwordToggle')));
    await tester.pumpAndSettle();
    expect(password().obscureText, isFalse);
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);

    await tester.tap(find.byKey(const Key('passwordToggle')));
    await tester.pumpAndSettle();
    expect(password().obscureText, isTrue);
  });
}
