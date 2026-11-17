import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_error_message.dart';
import '../bloc/auth_state.dart';
import '../widgets/email_auth_form.dart';
import '../widgets/email_auth_header.dart';

/// Email sign-in/sign-up screen. Matches `EmailAuth.dc.html`: back chevron,
/// heading, segmented control, then [EmailAuthForm].
@RoutePage()
class EmailAuthScreen extends StatelessWidget {
  const EmailAuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: const _EmailAuthBody(),
    );
  }
}

class _EmailAuthBody extends StatelessWidget {
  const _EmailAuthBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.bg,
      resizeToAvoidBottomInset: true,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (BuildContext context, AuthState state) => state.whenOrNull(
          resetEmailSent: () =>
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.resetEmailSent))),
          failure: (AuthErrorCode code, String? message) {
            AppHaptics.error();
            return ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(authErrorMessage(l10n, code, message))),
            );
          },
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                bottom:
                    MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EmailAuthHeader(title: l10n.emailAuthTitle),
                  const SizedBox(height: AppSpacing.space2),
                  const EmailAuthForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
