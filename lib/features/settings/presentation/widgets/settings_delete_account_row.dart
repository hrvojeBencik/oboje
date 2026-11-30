import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../bloc/delete_account_cubit.dart';
import '../bloc/delete_account_state.dart';
import 'settings_group.dart';

/// The destructive "Delete account" row in the ACCOUNT group. Tapping it
/// opens a confirmation that says what is deleted and what the partner
/// keeps and requires typing the confirmation phrase. On success nothing
/// navigates here: `SessionCubit` sees the session end, wipes the local
/// data and returns to the Welcome screen.
class SettingsDeleteAccountRow extends StatelessWidget {
  const SettingsDeleteAccountRow({super.key});

  Future<void> _ask(BuildContext context, DeleteAccountCubit cubit) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.settingsDeleteAccountTitle,
      body: context.isSolo
          ? l10n.settingsDeleteAccountBodySolo(l10n.appName)
          : l10n.settingsDeleteAccountBody(l10n.appName),
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.settingsDeleteAccountConfirm,
      confirmPhrase: l10n.settingsDeleteAccountPhrase,
      confirmPhraseHint: l10n.settingsDeleteAccountTypeHint(
        l10n.settingsDeleteAccountPhrase,
      ),
    );
    if (confirmed) await cubit.delete();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocProvider<DeleteAccountCubit>(
      create: (_) => getIt<DeleteAccountCubit>(),
      child: BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
        listener: (BuildContext context, DeleteAccountState state) {
          final String? message = switch (state) {
            DeleteAccountOffline() => l10n.settingsDeleteAccountOffline,
            DeleteAccountFailed() => l10n.settingsDeleteAccountFailed,
            _ => null,
          };
          if (message == null) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
          context.read<DeleteAccountCubit>().reset();
        },
        builder: (BuildContext context, DeleteAccountState state) =>
            SettingsRow(
              onTap: state is DeleteAccountWorking
                  ? null
                  : () => _ask(context, context.read<DeleteAccountCubit>()),
              child: Text(
                l10n.settingsDeleteAccount,
                style: context.textStyles.label.copyWith(
                  color: context.colors.negative,
                ),
              ),
            ),
      ),
    );
  }
}
