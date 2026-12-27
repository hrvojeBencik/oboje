import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../session/presentation/bloc/session_cubit.dart';
import '../../../session/presentation/bloc/session_state.dart';

/// "Start without an account" and the "or sign in" line under it. Draws
/// nothing while an expired session's unsynced changes are kept on the phone
/// (`SessionSignedOut.canStartGuest`): they wait for their owner.
class GuestStartButton extends StatefulWidget {
  const GuestStartButton({super.key});

  @override
  State<GuestStartButton> createState() => _GuestStartButtonState();
}

class _GuestStartButtonState extends State<GuestStartButton> {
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return BlocBuilder<SessionCubit, SessionState>(
      bloc: getIt<SessionCubit>(),
      builder: (BuildContext context, SessionState state) {
        if (state is SessionSignedOut && !state.canStartGuest) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            AppButton(
              key: const Key('guestStartButton'),
              label: l10n.guestStart,
              loading: _starting,
              onPressed: _starting ? null : _start,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.space3),
              child: Text(
                l10n.guestOrSignIn,
                style: context.textStyles.caption,
              ),
            ),
          ],
        );
      },
    );
  }
}
