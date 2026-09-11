import '../../../../core/l10n/app_localizations.dart';
import 'auth_state.dart';

/// Resolves an [AuthErrorCode] (and, for [AuthErrorCode.provider], its
/// accompanying raw [message]) to user-facing text.
///
/// Cubits have no [BuildContext] and so cannot call [AppLocalizations]
/// directly; [AuthState.failure] carries a code instead, and the screens
/// (which do have a [BuildContext]) resolve it here. [AuthErrorCode.provider]
/// carries the provider/server's own error text as [message] and that is
/// shown as-is; a `null` [message] means the failure was generic/unmapped
/// (e.g. a network error that must not leak backend details like a
/// hostname), so [AppLocalizations.genericError] is shown instead.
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
      return message ?? l10n.genericError;
  }
}
