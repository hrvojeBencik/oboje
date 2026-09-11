import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_avatar.dart';
import '../../../pairing/domain/entities/partnership.dart';
import '../../../pairing/domain/repositories/partnership_repository.dart';
import '../../../pairing/domain/usecases/disconnect_partnership_use_case.dart';
import '../../../pairing/presentation/bloc/pairing_error_message.dart';
import '../../../profile/domain/entities/profile.dart';
import 'settings_group.dart';

/// The PARTNER group in `Settings.dc.html`: avatar, name, "Connected
/// since", and a danger-colored Disconnect row that confirms then calls
/// [DisconnectPartnershipUseCase].
class SettingsPartnerSection extends StatelessWidget {
  const SettingsPartnerSection({
    super.key,
    required this.partner,
    required this.partnership,
    required this.onDisconnected,
  });

  final Profile partner;
  final Partnership partnership;
  final VoidCallback onDisconnected;

  Future<void> _confirmDisconnect(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.settingsDisconnectConfirmTitle(partner.displayName)),
        content: Text(l10n.settingsDisconnectConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.settingsDisconnect,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await getIt<DisconnectPartnershipUseCase>()();
      onDisconnected();
    } on PairingFailure catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pairingErrorMessage(l10n, e.code))),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String connectedSince = partnership.connectedAt == null
        ? ''
        : l10n.settingsConnectedSince(
            DateFormat('d MMM yyyy').format(partnership.connectedAt!.toLocal()),
          );
    return SettingsGroup(
      caption: l10n.settingsPartnerSection,
      rows: [
        SettingsRow(
          child: Row(
            children: [
              AppAvatar(
                initials: partner.displayName.isEmpty
                    ? '?'
                    : partner.displayName[0].toUpperCase(),
                tone: AppAvatarTone.finance,
              ),
              const SizedBox(width: AppSizes.s16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(partner.displayName, style: AppTextStyles.label),
                  Text(connectedSince, style: AppTextStyles.caption),
                ],
              ),
            ],
          ),
        ),
        SettingsRow(
          onTap: () => _confirmDisconnect(context),
          child: Text(
            l10n.settingsDisconnect,
            style: AppTextStyles.label.copyWith(color: AppColors.danger),
          ),
        ),
      ],
    );
  }
}
