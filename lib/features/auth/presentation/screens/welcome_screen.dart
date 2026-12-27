import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/debug/component_gallery_screen.dart';
import '../../../../shared/widgets/app_entrance.dart';
import '../bloc/auth_cubit.dart';
import '../widgets/auth_backdrop.dart';
import '../widgets/auth_failure_listener.dart';
import '../widgets/guest_start_button.dart';
import '../widgets/social_sign_in_buttons.dart';
import '../widgets/oboje_logo_mark.dart';

/// Landing screen for signed-out users: logo mark, title and tagline over
/// [AuthBackdrop]'s drifting icon field and accent glow, then the three
/// sign-in entry points. Each part rises in, one after another.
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
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: AuthFailureListener(
        child: AuthBackdrop(
          clearAt: const Alignment(0, -0.27),
          child: SafeArea(
            // Fills the screen, and scrolls where the content is taller:
            // small phones and large text.
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space6,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: const IntrinsicHeight(child: _WelcomeContent()),
                    ),
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        const SizedBox(height: AppSpacing.space4),
        const Spacer(flex: 3),
        AppEntrance(
          // Debug builds only: long-press the logo for the component gallery.
          child: GestureDetector(
            onLongPress: kDebugMode
                ? () => openComponentGallery(context)
                : null,
            child: const _LogoBadge(),
          ),
        ),
        const SizedBox(height: AppSpacing.space6),
        AppEntrance(
          index: 1,
          child: Text(l10n.appName, style: context.textStyles.display),
        ),
        const SizedBox(height: AppSpacing.space2),
        AppEntrance(
          index: 2,
          child: Text(
            l10n.welcomeTagline,
            textAlign: TextAlign.center,
            style: context.textStyles.body.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space6),
        const Spacer(flex: 4),
        const AppEntrance(index: 3, child: GuestStartButton()),
        const AppEntrance(index: 4, child: SocialSignInButtons()),
        const SizedBox(height: AppSpacing.space8),
      ],
    );
  }
}

/// The logo on a soft disc with a thin ring, so it sits on the icon field
/// like an app icon rather than floating in it.
class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Container(
      width: 112,
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.surface,
        border: Border.all(color: c.accent.withValues(alpha: 0.28)),
        boxShadow: [
          BoxShadow(
            color: c.accent.withValues(alpha: 0.30),
            blurRadius: 40,
            spreadRadius: -6,
          ),
        ],
      ),
      child: const ObojeLogoMark(width: 64),
    );
  }
}
