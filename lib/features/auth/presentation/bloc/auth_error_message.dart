import '../../../../core/l10n/app_localizations.dart';
import 'auth_state.dart';

/// Resolves an [AuthErrorCode] (and, for [AuthErrorCode.provider], its
/// accompanying raw [message]) to user-facing text.
///
/// Cubits have no [BuildContext] and so cannot call [AppLocalizations]
/// directly; [AuthState.failure] carries a code instead, and the screens
/// (which do have a [BuildContext]) resolve it here. [AuthErrorCode.provider]
/// is always emitted with a non-null [message] (the provider/server's own
/// error text), so that is shown as-is rather than through l10n.
String authErrorMessage(
  AppLocalizations l10n,
  AuthErrorCode code,
  String? message,
) {
  switch (code) {
    case AuthErrorCode.invalidEmail:
      return l10n.invalidEmail;
    case AuthErrorCode.passwordTooShort:
      return l10n.passwordTooShort;
    case AuthErrorCode.provider:
      return message ?? '';
  }
}
