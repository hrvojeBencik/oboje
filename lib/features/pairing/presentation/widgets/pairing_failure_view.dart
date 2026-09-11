import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../bloc/pairing_cubit.dart';
import '../bloc/pairing_error_message.dart';

/// `PairingState.failure`: an unrecoverable `create_partnership` error,
/// with a way back to the choose step.
class PairingFailureView extends StatelessWidget {
  const PairingFailureView({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            pairingErrorMessage(l10n, code),
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),
          const SizedBox(height: AppSizes.s16),
          AppButton(
            label: l10n.pairingGenerateInstead,
            expand: false,
            onPressed: context.read<PairingCubit>().backToChoose,
          ),
        ],
      ),
    );
  }
}
