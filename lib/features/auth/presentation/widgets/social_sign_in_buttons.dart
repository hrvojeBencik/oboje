import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_state.dart';
import 'brand_logos.dart';

/// Apple / Google / email entry points in the welcome screen's
/// sign-in sheet and on `GuestAccountScreen`, each with its provider's mark. Apple is left out on Android, where it has no native
/// sheet and would need a web flow the backend is not set up for.
class SocialSignInButtons extends StatelessWidget {
  const SocialSignInButtons({super.key, this.onEmail});

  /// Defaults to opening the email screen.
  final VoidCallback? onEmail;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthCubit cubit = context.read<AuthCubit>();
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (BuildContext context, AuthState state) {
        final bool submitting = state is AuthSubmitting;
        return Column(
          children: [
            if (defaultTargetPlatform != TargetPlatform.android) ...[
              AppButton(
                label: l10n.continueWithApple,
                icon: const AppleLogo(),
                variant: AppButtonVariant.dark,
                onPressed: submitting ? null : cubit.signInWithApple,
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            AppButton(
              label: l10n.continueWithGoogle,
              icon: const GoogleLogo(),
              variant: AppButtonVariant.secondary,
              onPressed: submitting ? null : cubit.signInWithGoogle,
            ),
            const SizedBox(height: AppSpacing.space3),
            AppButton(
              label: l10n.continueWithEmail,
              icon: const Icon(Icons.mail_outline_rounded),
              variant: AppButtonVariant.ghost,
              onPressed: submitting
                  ? null
                  : onEmail ??
                        () => context.router.push(const EmailAuthRoute()),
            ),
          ],
        );
      },
    );
  }
}
