import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_error_message.dart';
import '../bloc/auth_state.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../widgets/twogether_logo_mark.dart';

/// Landing screen for signed-out users. Matches `Welcome.dc.html`: logo
/// mark, title, tagline, then the three sign-in entry points.
@RoutePage()
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>(),
      child: const _WelcomeBody(),
    );
  }
}

class _WelcomeBody extends StatelessWidget {
  const _WelcomeBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (BuildContext context, AuthState state) => state.whenOrNull(
          failure: (AuthErrorCode code, String? message) =>
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(authErrorMessage(l10n, code, message))),
              ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.s24),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const TwogetherLogoMark(),
                const SizedBox(height: AppSizes.s16),
                Text(l10n.appName, style: AppTextStyles.display),
                const SizedBox(height: AppSizes.s8),
                Text(
                  l10n.welcomeTagline,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const Spacer(flex: 4),
                const SocialSignInButtons(),
                const SizedBox(height: AppSizes.s48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
