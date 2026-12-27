import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../auth/presentation/widgets/oboje_logo_mark.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../session/presentation/bloc/session_state.dart';

/// First screen shown on launch. `SessionNavigator` (in `app.dart`)
/// replaces this with the right screen as soon as `SessionCubit` reports
/// its first non-loading, non-[SessionOffline] state — `SessionCubit.start`
/// is called once from `main.dart`, right after DI is configured, before
/// `runApp`.
///
/// While the state is [SessionOffline] (nothing mirrored locally on this
/// device yet, and the remote profile/partnership read hasn't answered
/// within [SessionCubit.remoteTimeout]), this screen stays up and shows a
/// message plus a manual "Retry" action on top of the automatic retry loop
/// `SessionCubit` already keeps running.
@RoutePage()
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// The native launch screen's background (`LaunchScreen.storyboard`,
  /// Android `ic_launcher_background`), so the hand-off from the native
  /// launch screen to Flutter is seamless.
  static const Color launchBackground = Color(0xFF1F4BFF);

  /// The native launch image is a 120 pt box with the mark at 78 % of the
  /// icon grid; this is the resulting width of the mark itself.
  static const double launchMarkWidth = 120 * 0.78 * 949 / 1024;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: launchBackground,
        body: Stack(
          alignment: Alignment.center,
          children: [
            ObojeLogoMark(
              width: launchMarkWidth,
              color: Colors.white,
              semanticLabel: l10n.appName,
            ),
            // Below the mark, so the mark itself never moves.
            Align(
              alignment: const Alignment(0, 0.5),
              child: BlocBuilder<SessionCubit, SessionState>(
                bloc: getIt<SessionCubit>(),
                builder: (context, state) {
                  if (state is! SessionOffline) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.splashOffline,
                          textAlign: TextAlign.center,
                          style: context.textStyles.body.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        TextButton(
                          onPressed: () => getIt<SessionCubit>().retry(),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: Text(l10n.splashRetry),
                        ),
                        // Back to what they had without an account.
                        if (getIt<SessionCubit>().canCancelGuestSignIn)
                          TextButton(
                            key: const Key('splashCancel'),
                            onPressed: () =>
                                getIt<SessionCubit>().cancelGuestSignIn(),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                            ),
                            child: Text(l10n.settingsCancel),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
