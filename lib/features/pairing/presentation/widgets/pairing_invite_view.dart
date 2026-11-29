import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/share/invite_sharer.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../domain/entities/partnership.dart';
import '../bloc/pairing_cubit.dart';
import 'generate_code_card.dart';

/// `PairingState.invite`: the solo space's code, a primary share-invite
/// action (system share sheet), a secondary copy-code action and the way
/// to enter the partner's code instead.
class PairingInviteView extends StatelessWidget {
  const PairingInviteView({super.key, required this.space, this.sharer});

  final Partnership space;

  /// Defaults to the registered [InviteSharer]; tests pass a fake.
  final InviteSharer? sharer;

  Future<void> _share(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    // The iPad share popover needs an anchor; use the button that was
    // tapped.
    final RenderObject? box = context.findRenderObject();
    final Rect? origin = box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    await (sharer ?? getIt<InviteSharer>()).share(
      l10n.pairingInviteMessage(l10n.appName, space.inviteCode),
      origin: origin,
    );
  }

  Future<void> _copyCode(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: space.inviteCode));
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
          l10n.pairingInviteSubtitle,
          style: context.textStyles.body.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        GenerateCodeCard(partnership: space, onNewCode: cubit.refreshCode),
        const SizedBox(height: AppSpacing.space4),
        Builder(
          builder: (BuildContext buttonContext) => AppButton(
            label: l10n.pairingShareInvite,
            icon: Icon(
              Icons.ios_share,
              color: context.colors.onAccent,
              size: 20,
            ),
            onPressed: () => _share(buttonContext),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        AppButton(
          label: l10n.pairingCopyCode,
          variant: AppButtonVariant.secondary,
          onPressed: () => _copyCode(context),
        ),
        const SizedBox(height: AppSpacing.space6),
        GestureDetector(
          onTap: cubit.startEnter,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.space2),
            child: Text(
              l10n.pairingHaveCode,
              textAlign: TextAlign.center,
              style: context.textStyles.label.copyWith(
                color: context.colors.accentText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
