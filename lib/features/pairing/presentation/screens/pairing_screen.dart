import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/pairing_cubit.dart';
import '../bloc/pairing_state.dart';
import '../widgets/pairing_entering_view.dart';
import '../widgets/pairing_connected_view.dart';
import '../widgets/pairing_failure_view.dart';
import '../widgets/pairing_header.dart';
import '../widgets/pairing_waiting_view.dart';
import 'pairing_choose_view.dart';

/// Pair-up flow: choose a mode, then either generate a code and wait, or
/// enter a partner's code. Matches `PairingGenerate.dc.html` /
/// `PairingEnter.dc.html`.
@RoutePage()
class PairingScreen extends StatelessWidget {
  const PairingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PairingCubit>(),
      child: const _PairingBody(),
    );
  }
}

class _PairingBody extends StatelessWidget {
  const _PairingBody();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: BlocBuilder<PairingCubit, PairingState>(
          builder: (BuildContext context, PairingState state) {
            // Only the "waiting" and "entering" states get a working back
            // chevron (back to "choose"); the pending partnership on the
            // server stays valid, so re-entering "choose" and tapping
            // Generate again just shows the same code (see
            // PairingCubit.startGenerate). Other states show the settings
            // shortcut instead - see PairingHeader.
            final VoidCallback? onBack = switch (state) {
              PairingWaiting() ||
              PairingEntering() => context.read<PairingCubit>().backToChoose,
              _ => null,
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PairingHeader(title: l10n.pairingTitle, onBack: onBack),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      AppSpacing.space2,
                      AppSpacing.space4,
                      AppSpacing.space4,
                    ),
                    child: switch (state) {
                      PairingChoose() => const PairingChooseView(),
                      PairingGenerating() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      PairingWaiting(:final pending) => PairingWaitingView(
                        pending: pending,
                      ),
                      PairingConnected(:final partnerName) =>
                        PairingConnectedView(partnerName: partnerName),
                      PairingEntering() => const PairingEnteringView(),
                      PairingFailureState(:final code) => PairingFailureView(
                        code: code,
                      ),
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
