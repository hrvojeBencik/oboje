import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/sign_out_cubit.dart';
import '../bloc/sign_out_state.dart';
import 'settings_group.dart';

/// The ACCOUNT group in `Settings.dc.html`: sign out. Does not navigate;
/// `SessionCubit` (Task 6) reacts to `AuthRepository.authState` once the
/// session actually ends. If changes are still unsynced after one sync
/// attempt, [SignOutCubit] asks for confirmation first.
class SettingsAccountSection extends StatelessWidget {
  const SettingsAccountSection({super.key});

  Future<void> _confirm(BuildContext context, int pendingCount) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SignOutCubit cubit = context.read<SignOutCubit>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.settingsSignOutUnsyncedTitle),
        content: Text(l10n.settingsSignOutUnsyncedBody(pendingCount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.settingsSignOutAnyway,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cubit.confirm();
    } else {
      cubit.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<SignOutCubit>(
      create: (_) => getIt<SignOutCubit>(),
      child: BlocConsumer<SignOutCubit, SignOutState>(
        listener: (BuildContext context, SignOutState state) {
          switch (state) {
            case SignOutNeedsConfirmation(:final pendingCount):
              _confirm(context, pendingCount);
            case SignOutFailed():
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(l10n.genericError)));
            case SignOutIdle():
            case SignOutWorking():
              break;
          }
        },
        builder: (BuildContext context, SignOutState state) => SettingsGroup(
          caption: l10n.settingsAccountSection,
          rows: [
            SettingsRow(
              onTap: state is SignOutWorking
                  ? null
                  : context.read<SignOutCubit>().requestSignOut,
              child: Text(l10n.settingsSignOut, style: AppTextStyles.label),
            ),
          ],
        ),
      ),
    );
  }
}
