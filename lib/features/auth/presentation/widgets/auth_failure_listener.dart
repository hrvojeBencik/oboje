import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_error_message.dart';
import '../bloc/auth_state.dart';

/// Shows a failed sign-in as a snack bar, for the screens that carry
/// `SocialSignInButtons`. Under an open sheet only the haptic plays: the
/// sign-in sheet shows the message itself.
class AuthFailureListener extends StatelessWidget {
  const AuthFailureListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocListener<AuthCubit, AuthState>(
      listener: (BuildContext context, AuthState state) => state.whenOrNull(
        failure: (AuthErrorCode code, String? message) {
          AppHaptics.error();
          if (!(ModalRoute.isCurrentOf(context) ?? true)) return null;
          return ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(authErrorMessage(l10n, code, message))),
          );
        },
      ),
      child: child,
    );
  }
}
