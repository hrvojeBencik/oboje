import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../bloc/auth_cubit.dart';
import '../guest_account_prompt.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/email_auth_header.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../widgets/terms_caption.dart';

/// Where a guest creates an account or signs in: why it is needed now
/// ([source]), then the same sign-in buttons as the welcome screen. Success
/// does not navigate here; `SessionNavigator` follows the session.
@RoutePage()
class GuestAccountScreen extends StatelessWidget {
  const GuestAccountScreen({super.key, required this.source});

  final GuestAccountSource source;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String body = switch (source) {
      GuestAccountSource.invite => l10n.guestAccountBodyInvite,
      GuestAccountSource.plus => l10n.guestAccountBodyPlus,
      GuestAccountSource.settings => l10n.guestAccountBodySettings,
    };
    return BlocProvider<AuthCubit>(
      create: (_) => getIt<AuthCubit>(),
      child: Scaffold(
        backgroundColor: context.colors.bg,
        body: AuthFailureListener(
          child: AuthBackdrop(
            glowCenter: const Alignment(-0.6, -1.1),
            fadeFrom: 0.02,
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  0,
                  AppSpacing.space4,
                  AppSpacing.space6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EmailAuthHeader(title: l10n.guestAccountTitle),
                    const SizedBox(height: AppSpacing.space2),
                    AppEntrance(
                      child: Text(
                        body,
                        style: context.textStyles.body.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    const AppEntrance(index: 1, child: SocialSignInButtons()),
                    const SizedBox(height: AppSpacing.space4),
                    const TermsCaption(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
