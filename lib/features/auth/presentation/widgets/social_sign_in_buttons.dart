import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';

/// Apple / Google / email entry points shown on [WelcomeScreen], matching
/// `Welcome.dc.html`.
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthCubit cubit = context.read<AuthCubit>();
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (BuildContext context, AuthState state) {
        final bool submitting = state is AuthSubmitting;
        return Column(
          children: [
            AppButton(
              label: l10n.continueWithApple,
              variant: AppButtonVariant.dark,
              onPressed: submitting ? null : cubit.signInWithApple,
            ),
            const SizedBox(height: AppSizes.s12),
            AppButton(
              label: l10n.continueWithGoogle,
              variant: AppButtonVariant.secondary,
              onPressed: submitting ? null : cubit.signInWithGoogle,
            ),
            const SizedBox(height: AppSizes.s12),
            AppButton(
              label: l10n.continueWithEmail,
              variant: AppButtonVariant.ghost,
              onPressed: submitting
                  ? null
                  : () => context.router.push(const EmailAuthRoute()),
            ),
            const SizedBox(height: AppSizes.s16),
            Text(
              l10n.termsCaption,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption,
            ),
          ],
        );
      },
    );
  }
}
