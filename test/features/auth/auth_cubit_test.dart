import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:twogether_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:twogether_app/features/auth/domain/usecases/send_password_reset_use_case.dart';
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_apple_use_case.dart';
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_email_use_case.dart';
import 'package:twogether_app/features/auth/domain/usecases/sign_in_with_google_use_case.dart';
import 'package:twogether_app/features/auth/domain/usecases/sign_out_use_case.dart';
import 'package:twogether_app/features/auth/domain/usecases/sign_up_with_email_use_case.dart';
import 'package:twogether_app/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:twogether_app/features/auth/presentation/bloc/auth_state.dart';

class _MockSignInWithApple extends Mock implements SignInWithAppleUseCase {}

class _MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class _MockSignInWithEmail extends Mock implements SignInWithEmailUseCase {}

class _MockSignUpWithEmail extends Mock implements SignUpWithEmailUseCase {}

class _MockSendPasswordReset extends Mock implements SendPasswordResetUseCase {}

class _MockSignOut extends Mock implements SignOutUseCase {}

void main() {
  late _MockSignInWithApple signInWithApple;
  late _MockSignInWithGoogle signInWithGoogle;
  late _MockSignInWithEmail signInWithEmail;
  late _MockSignUpWithEmail signUpWithEmail;
  late _MockSendPasswordReset sendPasswordReset;
  late _MockSignOut signOut;

  AuthCubit buildCubit() => AuthCubit(
    signInWithApple,
    signInWithGoogle,
    signInWithEmail,
    signUpWithEmail,
    sendPasswordReset,
    signOut,
  );

  setUp(() {
    signInWithApple = _MockSignInWithApple();
    signInWithGoogle = _MockSignInWithGoogle();
    signInWithEmail = _MockSignInWithEmail();
    signUpWithEmail = _MockSignUpWithEmail();
    sendPasswordReset = _MockSendPasswordReset();
    signOut = _MockSignOut();
  });

  group('AuthCubit', () {
    blocTest<AuthCubit, AuthState>(
      'email sign-in success emits submitting then idle',
      setUp: () {
        when(
          () => signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async {});
      },
      build: buildCubit,
      act: (cubit) => cubit.signInWithEmail('mia@example.com', 'password1'),
      expect: () => const <AuthState>[
        AuthState.submitting(AuthMethod.email),
        AuthState.idle(),
      ],
      verify: (_) {
        verify(
          () =>
              signInWithEmail(email: 'mia@example.com', password: 'password1'),
        ).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'invalid email emits failure and never calls the use case',
      build: buildCubit,
      act: (cubit) => cubit.signInWithEmail('not-an-email', 'password1'),
      expect: () => const <AuthState>[
        AuthState.failure(AuthErrorCode.invalidEmail),
      ],
      verify: (_) {
        verifyNever(
          () => signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        );
      },
    );

    blocTest<AuthCubit, AuthState>(
      'short password emits failure and never calls the use case',
      build: buildCubit,
      act: (cubit) => cubit.signInWithEmail('mia@example.com', 'short'),
      expect: () => const <AuthState>[
        AuthState.failure(AuthErrorCode.passwordTooShort),
      ],
      verify: (_) {
        verifyNever(
          () => signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        );
      },
    );

    blocTest<AuthCubit, AuthState>(
      'use case failure emits submitting then failure',
      setUp: () {
        when(
          () => signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(const AuthFailure('Invalid login credentials'));
      },
      build: buildCubit,
      act: (cubit) => cubit.signInWithEmail('mia@example.com', 'password1'),
      expect: () => const <AuthState>[
        AuthState.submitting(AuthMethod.email),
        AuthState.failure(
          AuthErrorCode.provider,
          message: 'Invalid login credentials',
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'a non-AuthFailure exception (e.g. a raw network error) emits '
      'submitting then a generic provider failure, never the raw '
      'exception text',
      setUp: () {
        when(
          () => signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(Exception('boom'));
      },
      build: buildCubit,
      act: (cubit) => cubit.signInWithEmail('mia@example.com', 'password1'),
      expect: () => const <AuthState>[
        AuthState.submitting(AuthMethod.email),
        AuthState.failure(AuthErrorCode.provider, message: null),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'apple cancelled emits submitting then idle',
      setUp: () {
        when(() => signInWithApple())
            .thenThrow(const AuthFailure('cancelled', cancelled: true));
      },
      build: buildCubit,
      act: (cubit) => cubit.signInWithApple(),
      expect: () => const <AuthState>[
        AuthState.submitting(AuthMethod.apple),
        AuthState.idle(),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'sendReset emits submitting then resetEmailSent',
      setUp: () {
        when(() => sendPasswordReset(any())).thenAnswer((_) async {});
      },
      build: buildCubit,
      act: (cubit) => cubit.sendReset('mia@example.com'),
      expect: () => const <AuthState>[
        AuthState.submitting(AuthMethod.email),
        AuthState.resetEmailSent(),
      ],
    );
  });
}
