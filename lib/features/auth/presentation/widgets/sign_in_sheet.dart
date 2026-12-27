import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_bottom_sheet.dart';
import '../bloc/auth_cubit.dart';
import '../bloc/auth_error_message.dart';
import '../bloc/auth_state.dart';
import 'social_sign_in_buttons.dart';

/// Opens the sign-in choices (Apple, Google, email) over the welcome screen,
/// driven by the [AuthCubit] above [context] so that closing the sheet never
/// cuts off a sign-in under way. Resolves to whether email was chosen; the
/// caller then opens the email screen. A successful sign-in needs no result:
/// `SessionNavigator` replaces the welcome screen, and this sheet with it.
Future<bool> showSignInSheet(BuildContext context) async {
  final AuthCubit cubit = context.read<AuthCubit>();
  final bool? withEmail = await AppBottomSheet.show<bool>(
    context,
    title: AppLocalizations.of(context).settingsGuestAccount,
    child: BlocProvider<AuthCubit>.value(
      value: cubit,
      child: const _SignInSheet(),
    ),
  );
  return withEmail ?? false;
}

class _SignInSheet extends StatefulWidget {
  const _SignInSheet();

  @override
  State<_SignInSheet> createState() => _SignInSheetState();
}

class _SignInSheetState extends State<_SignInSheet> {
  /// Shown here because a snack bar would sit behind the sheet.
  String? _error;

  void _onState(BuildContext context, AuthState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(
      () => _error = state.whenOrNull(
        failure: (AuthErrorCode code, String? message) =>
            authErrorMessage(l10n, code, message),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? error = _error;
    return BlocListener<AuthCubit, AuthState>(
      listener: _onState,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space3),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  key: const Key('signInError'),
                  style: context.textStyles.body.copyWith(
                    color: context.colors.negative,
                  ),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.space2),
          SocialSignInButtons(onEmail: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
  }
}
