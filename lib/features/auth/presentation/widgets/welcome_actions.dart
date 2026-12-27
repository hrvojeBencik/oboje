import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/analytics/analytics.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../session/presentation/bloc/session_state.dart';
import 'sign_in_sheet.dart';

/// The welcome screen's one filled button, "Start without an account", and a
/// quiet "Sign in" under it that opens [showSignInSheet]. While an expired
/// session's unsynced changes are kept on the phone
/// (`SessionSignedOut.canStartGuest`) they wait for their owner, so signing
/// in is the only, filled, button.
class WelcomeActions extends StatefulWidget {
  const WelcomeActions({super.key});

  @override
  State<WelcomeActions> createState() => _WelcomeActionsState();
}

class _WelcomeActionsState extends State<WelcomeActions> {
  bool _starting = false;

  Future<void> _start() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String failed = AppLocalizations.of(context).genericError;
    setState(() => _starting = true);
    try {
      await getIt<SessionCubit>().startGuest();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _signIn() async {
    Analytics.track(AnalyticsEvent.authOptionsOpened);
    final bool withEmail = await showSignInSheet(context);
    if (!withEmail || !mounted) return;
    await context.router.push(const EmailAuthRoute());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<SessionCubit, SessionState>(
      bloc: getIt<SessionCubit>(),
      builder: (BuildContext context, SessionState state) {
        final bool canStart = state is! SessionSignedOut || state.canStartGuest;
        return Column(
          spacing: AppSpacing.space1,
          children: [
            if (canStart)
              AppButton(
                key: const Key('guestStartButton'),
                label: l10n.guestStart,
                loading: _starting,
                onPressed: _starting ? null : _start,
              ),
            AppButton(
              key: const Key('welcomeSignInButton'),
              label: l10n.signIn,
              variant: canStart
                  ? AppButtonVariant.ghost
                  : AppButtonVariant.primary,
              onPressed: _starting ? null : _signIn,
            ),
          ],
        );
      },
    );
  }
}
