import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_error_message.dart';
import '../bloc/auth_state.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/email_auth_form.dart';
import '../widgets/email_auth_header.dart';

/// Email sign-in/sign-up screen: back chevron and heading over the same
/// icon field as the welcome screen (fading out early), then
/// [EmailAuthForm] on a raised card.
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
        child: AuthBackdrop(
          glowCenter: const Alignment(-0.6, -1.1),
          fadeFrom: 0.02,
          child: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.space4,
                0,
                AppSpacing.space4,
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EmailAuthHeader(title: l10n.emailAuthTitle),
                  AppEntrance(
                    child: Text(
                      l10n.emailAuthSubtitle,
                      style: context.textStyles.body.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space6),
                  AppEntrance(
                    index: 1,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.space5),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.radiusLg),
                        border: Border.all(color: context.colors.line),
                      ),
                      child: const EmailAuthForm(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
