import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/partnership.dart';
import '../bloc/pairing_cubit.dart';
import 'currency_picker_row.dart';
import 'generate_code_card.dart';

/// `PairingState.waiting`: the generated code, a copy-to-clipboard share
/// action, the (now locked, read-only) currency and a waiting status row.
/// Matches `PairingGenerate.dc.html`.
class PairingWaitingView extends StatelessWidget {
  const PairingWaitingView({super.key, required this.pending});

  final Partnership pending;

  Future<void> _copyCode(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: pending.inviteCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.pairingCodeCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PairingCubit cubit = context.read<PairingCubit>();
    return ListView(
      children: [
        Text(
          l10n.pairingGenerateSubtitle,
          style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
        ),
        const SizedBox(height: AppSizes.s16),
        GenerateCodeCard(partnership: pending),
        const SizedBox(height: AppSizes.s16),
        AppButton(
          label: l10n.pairingShareCode,
          icon: const Icon(
            Icons.ios_share,
            color: AppColors.onAccent,
            size: 20,
          ),
          onPressed: () => _copyCode(context),
        ),
        const SizedBox(height: AppSizes.s16),
        CurrencyPickerRow(
          currency: pending.currency,
          enabled: false,
          onChanged: (_) {},
        ),
        const SizedBox(height: AppSizes.s32),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.access_time, size: 20, color: AppColors.textMuted),
            const SizedBox(width: AppSizes.s8),
            Text(
              l10n.pairingWaitingLabel,
              style: AppTextStyles.label.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.s16),
        GestureDetector(
          onTap: cubit.startEnter,
          child: Text(
            l10n.pairingHaveCodeInstead,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(color: AppColors.finance),
          ),
        ),
      ],
    );
  }
}
