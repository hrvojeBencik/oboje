import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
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
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.appName,
              style: AppTextStyles.display.copyWith(color: AppColors.accent),
            ),
            BlocBuilder<SessionCubit, SessionState>(
              bloc: getIt<SessionCubit>(),
              builder: (context, state) {
                if (state is! SessionOffline) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSizes.s32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.splashOffline,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSizes.s16),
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
