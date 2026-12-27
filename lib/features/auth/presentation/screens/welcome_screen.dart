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
import '../widgets/auth_failure_listener.dart';
import '../widgets/terms_caption.dart';
import '../widgets/welcome_actions.dart';
import '../widgets/welcome_headline.dart';
import '../widgets/welcome_mark.dart';

/// Landing screen for signed-out users: the Oboje mark running off the right
/// edge, one line on what the app is, and one filled button. Everything
/// about signing in waits in the sheet behind [WelcomeActions]' "Sign in".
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
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.space4),
        // Debug builds only: long-press the name for the component gallery.
        GestureDetector(
          onLongPress: kDebugMode ? () => openComponentGallery(context) : null,
          child: Text(l10n.appName, style: context.textStyles.title),
        ),
        const Expanded(child: AppEntrance(child: WelcomeMark())),
        AppEntrance(
          index: 1,
          child: WelcomeHeadline(
            l10n.welcomeHeadline,
            gutter: AppSpacing.space6,
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        AppEntrance(
          index: 2,
          child: Text(
            l10n.welcomeTagline,
            style: context.textStyles.bodyLg.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space8),
        const AppEntrance(index: 3, child: WelcomeActions()),
        const SizedBox(height: AppSpacing.space3),
        const AppEntrance(index: 4, child: TermsCaption()),
        const SizedBox(height: AppSpacing.space4),
      ],
    );
  }
}
