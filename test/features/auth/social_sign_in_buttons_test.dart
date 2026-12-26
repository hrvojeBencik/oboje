import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oboje_app/core/l10n/app_localizations.dart';
import 'package:oboje_app/core/theme/app_theme.dart';
import 'package:oboje_app/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:oboje_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:oboje_app/features/auth/presentation/widgets/social_sign_in_buttons.dart';

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  Future<void> pump(WidgetTester tester) {
    final _MockAuthCubit cubit = _MockAuthCubit();
    whenListen(
      cubit,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.idle(),
    );
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BlocProvider<AuthCubit>.value(
            value: cubit,
            child: const SocialSignInButtons(),
          ),
        ),
      ),
    );
  }

  testWidgets('iPhone offers Apple, Google and email', (tester) async {
    await pump(tester);
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android offers Google and email, not Apple', (tester) async {
    await pump(tester);
    expect(find.text('Continue with Apple'), findsNothing);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
