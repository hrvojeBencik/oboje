import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../bloc/session_cubit.dart';
import '../bloc/session_state.dart';

/// A guest signed in to an account that already has a space: asks whether
/// what they entered on this phone is added to it or deleted. Cancel signs
/// out again and changes nothing. The answer goes
/// to [SessionCubit.resolveGuestData]; `SessionNavigator` moves on.
@RoutePage()
class GuestDataScreen extends StatelessWidget {
  const GuestDataScreen({super.key});

  Future<void> _leave(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: l10n.settingsGuestEraseTitle,
      body: l10n.guestDataLeaveConfirmBody,
      cancelLabel: l10n.settingsCancel,
      confirmLabel: l10n.settingsGuestEraseConfirm,
    );
    if (confirmed) await getIt<SessionCubit>().resolveGuestData(bring: false);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: SingleChildScrollView(child: _Question())),
              AppButton(
                key: const Key('guestDataBring'),
                label: l10n.guestDataBring,
                onPressed: () =>
                    getIt<SessionCubit>().resolveGuestData(bring: true),
              ),
              const SizedBox(height: AppSpacing.space2),
              AppButton(
                key: const Key('guestDataLeave'),
                label: l10n.guestDataLeave,
                variant: AppButtonVariant.ghost,
                onPressed: () => _leave(context),
              ),
              const SizedBox(height: AppSpacing.space2),
              AppButton(
                key: const Key('guestDataCancel'),
                label: l10n.settingsCancel,
                variant: AppButtonVariant.ghost,
                onPressed: () => getIt<SessionCubit>().cancelGuestSignIn(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle body = context.textStyles.body.copyWith(
      color: context.colors.textMuted,
    );
    return BlocBuilder<SessionCubit, SessionState>(
      bloc: getIt<SessionCubit>(),
      builder: (BuildContext context, SessionState state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.space8),
          Text(l10n.guestDataTitle, style: context.textStyles.display),
          const SizedBox(height: AppSpacing.space4),
          Text(l10n.guestDataBody, style: body),
          if (state is SessionGuestData && state.moneyStays) ...[
            const SizedBox(height: AppSpacing.space4),
            Text(
              l10n.guestDataMoneyStays(state.partnership.currency),
              key: const Key('guestDataMoneyStays'),
              style: body.copyWith(color: context.colors.text),
            ),
          ],
        ],
      ),
    );
  }
}
