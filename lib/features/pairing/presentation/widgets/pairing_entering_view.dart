import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/pairing_cubit.dart';
import '../bloc/pairing_error_message.dart';
import '../bloc/pairing_state.dart';
import 'bring_data_dialog.dart';
import 'enter_code_cells.dart';

/// `PairingState.entering`: the six-cell code entry, an inline error and
/// Connect. When the user's own space holds data it also asks whether to
/// bring it along ([showBringDataDialog]), and after a currency mismatch
/// it offers joining with an empty space instead.
class PairingEnteringView extends StatelessWidget {
  const PairingEnteringView({super.key});

  Future<void> _askBring(BuildContext context) async {
    final PairingCubit cubit = context.read<PairingCubit>();
    final bool? bring = await showBringDataDialog(context);
    if (bring == null) {
      cubit.cancelBringChoice();
    } else {
      await cubit.confirmJoin(bringData: bring);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PairingCubit cubit = context.read<PairingCubit>();
    return BlocConsumer<PairingCubit, PairingState>(
      listenWhen: (PairingState previous, PairingState current) =>
          current is PairingEntering &&
          current.askBring &&
          !(previous is PairingEntering && previous.askBring),
      listener: (BuildContext context, PairingState state) =>
          _askBring(context),
      builder: (BuildContext context, PairingState state) {
        final PairingEntering entering = state as PairingEntering;
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.space6,
          ),
          children: [
            Text(
              l10n.pairingEnterSubtitle,
              style: context.textStyles.body.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.space6),
            EnterCodeCells(
              code: entering.code,
              onChanged: cubit.codeChanged,
              hasError: entering.errorCode != null,
            ),
            if (entering.errorCode != null) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                pairingErrorMessage(l10n, entering.errorCode!),
                textAlign: TextAlign.center,
                style: context.textStyles.caption.copyWith(
                  color: context.colors.negative,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space6),
            AppButton(
              label: l10n.pairingConnect,
              haptic: false,
              loading: entering.submitting,
              onPressed: entering.submitting || entering.askBring
                  ? null
                  : () async {
                      await cubit.submitCode();
                      // A failure shakes the cells (error haptic); a join
                      // that went through is the one success.
                      final PairingState after = cubit.state;
                      if (after is PairingEntering &&
                          after.errorCode == null &&
                          !after.askBring) {
                        AppHaptics.success();
                      }
                    },
            ),
            if (entering.errorCode == 'currency_mismatch') ...[
              const SizedBox(height: AppSpacing.space2),
              AppButton(
                label: l10n.bringDataFresh,
                variant: AppButtonVariant.secondary,
                onPressed: entering.submitting
                    ? null
                    : () => cubit.confirmJoin(bringData: false),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            GestureDetector(
              onTap: cubit.backToInvite,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.space2,
                ),
                child: Text(
                  l10n.pairingShowMyCode,
                  textAlign: TextAlign.center,
                  style: context.textStyles.label.copyWith(
                    color: context.colors.accentText,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
