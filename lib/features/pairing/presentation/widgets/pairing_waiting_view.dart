import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../domain/entities/partnership.dart';
import '../bloc/pairing_cubit.dart';
import 'currency_picker_row.dart';
import 'generate_code_card.dart';
import '../../../../shared/widgets/app_snack_bar.dart';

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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: AppSnackBarContent(
          message: l10n.pairingCodeCopied,
          confirm: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PairingCubit cubit = context.read<PairingCubit>();
    return ListView(
      children: [
        Text(
          l10n.pairingGenerateSubtitle,
          style: context.textStyles.body.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        GenerateCodeCard(partnership: pending),
        const SizedBox(height: AppSpacing.space4),
        AppButton(
          label: l10n.pairingShareCode,
          icon: Icon(Icons.ios_share, color: context.colors.onAccent, size: 20),
          onPressed: () => _copyCode(context),
        ),
        const SizedBox(height: AppSpacing.space4),
        CurrencyPickerRow(
          currency: pending.currency,
          enabled: false,
          onChanged: (_) {},
        ),
        const SizedBox(height: AppSpacing.space8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.access_time, size: 20, color: context.colors.textMuted),
            const SizedBox(width: AppSpacing.space2),
            Text(
              l10n.pairingWaitingLabel,
              style: context.textStyles.label.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        GestureDetector(
          onTap: cubit.startEnter,
          child: Text(
            l10n.pairingHaveCodeInstead,
            textAlign: TextAlign.center,
            style: context.textStyles.label.copyWith(
              color: context.colors.accentText,
            ),
          ),
        ),
      ],
    );
  }
}
