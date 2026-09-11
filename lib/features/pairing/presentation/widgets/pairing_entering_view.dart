import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/pairing_cubit.dart';
import '../bloc/pairing_error_message.dart';
import '../bloc/pairing_state.dart';
import 'enter_code_cells.dart';

/// `PairingState.entering`: the six-cell code entry, an inline error and
/// Connect, matching `PairingEnter.dc.html`.
class PairingEnteringView extends StatelessWidget {
  const PairingEnteringView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PairingCubit cubit = context.read<PairingCubit>();
    return BlocBuilder<PairingCubit, PairingState>(
      builder: (BuildContext context, PairingState state) {
        final PairingEntering entering = state as PairingEntering;
        return ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom + AppSizes.s24,
          ),
          children: [
            Text(
              l10n.pairingEnterSubtitle,
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSizes.s24),
            EnterCodeCells(code: entering.code, onChanged: cubit.codeChanged),
            if (entering.errorCode != null) ...[
              const SizedBox(height: AppSizes.s16),
              Text(
                pairingErrorMessage(l10n, entering.errorCode!),
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(color: AppColors.danger),
              ),
            ],
            const SizedBox(height: AppSizes.s24),
            AppButton(
              label: l10n.pairingConnect,
              onPressed: entering.submitting ? null : cubit.submitCode,
            ),
            const SizedBox(height: AppSizes.s16),
            GestureDetector(
              onTap: cubit.backToChoose,
              child: Text(
                l10n.pairingGenerateInstead,
                textAlign: TextAlign.center,
                style: AppTextStyles.label.copyWith(color: AppColors.finance),
              ),
            ),
          ],
        );
      },
    );
  }
}
