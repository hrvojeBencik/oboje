import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_large_title_header.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../session/presentation/bloc/session_state.dart';
import '../bloc/pairing_cubit.dart';
import '../bloc/pairing_state.dart';
import '../widgets/pairing_entering_view.dart';
import '../widgets/pairing_invite_view.dart';

/// Invite your partner: the code of the user's own (solo) space to share,
/// or the partner's code to enter instead.
///
/// With [firstRun] this is the optional step between the profile and Home,
/// and "Continue on my own" leaves it. Otherwise it is pushed from Settings
/// or the Home card and closes with the back link (and by itself once the
/// partner has joined).
@RoutePage()
class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PairingCubit>(),
      child: _PairingBody(firstRun: firstRun),
    );
  }
}

class _PairingBody extends StatelessWidget {
  const _PairingBody({required this.firstRun});

  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: BlocListener<SessionCubit, SessionState>(
          bloc: getIt<SessionCubit>(),
          // The partner joined while this screen was open: its job is done.
          // (First run moves on by itself, the session leaves the step.)
          listenWhen: (SessionState previous, SessionState current) =>
              !firstRun && current is SessionReady && !current.isSolo,
          listener: (BuildContext context, SessionState state) =>
              context.router.maybePop(),
          child: BlocBuilder<PairingCubit, PairingState>(
            builder: (BuildContext context, PairingState state) {
              // Entering goes back to the invite; the invite itself goes
              // back out of the screen, except on the first run, where
              // "Continue on my own" is the way on.
              final VoidCallback? onBack = switch (state) {
                PairingEntering() => context.read<PairingCubit>().backToInvite,
                _ when !firstRun => () => context.router.maybePop(),
                _ => null,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppLargeTitleHeader(
                    title: l10n.pairingTitle,
                    showBack: onBack != null,
                    onBack: onBack,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        AppSpacing.space2,
                        AppSpacing.space4,
                        AppSpacing.space4,
                      ),
                      child: switch (state) {
                        PairingLoading() => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        PairingInvite(:final space) => PairingInviteView(
                          space: space,
                        ),
                        PairingEntering() => const PairingEnteringView(),
                      },
                    ),
                  ),
                  if (firstRun && state is! PairingEntering)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        0,
                        AppSpacing.space4,
                        AppSpacing.space4,
                      ),
                      child: AppButton(
                        label: l10n.pairingContinueSolo,
                        variant: AppButtonVariant.secondary,
                        onPressed: getIt<SessionCubit>().completeInviteStep,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
