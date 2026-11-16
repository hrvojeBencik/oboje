import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appName,
              style: context.textStyles.display.copyWith(
                color: context.colors.accentText,
              ),
            ),
            BlocBuilder<SessionCubit, SessionState>(
              bloc: getIt<SessionCubit>(),
              builder: (context, state) {
                if (state is! SessionOffline) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.space8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.splashOffline,
                        textAlign: TextAlign.center,
                        style: context.textStyles.body.copyWith(
                          color: context.colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space4),
                      SizedBox(
                        width: 160,
                        child: AppButton(
                          label: l10n.splashRetry,
                          variant: AppButtonVariant.ghost,
                          onPressed: () => getIt<SessionCubit>().retry(),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
