import '../../../../core/l10n/app_localizations.dart';

/// Resolves a [PairingFailure](../../domain/repositories/partnership_repository.dart)
/// code (as threaded through [PairingEntering.errorCode]) to user-facing
/// text.
///
/// Cubits have no [BuildContext] and so cannot call [AppLocalizations]
/// directly; the pairing states carry a code instead, and the screens
/// (which do have a [BuildContext]) resolve it here.
String pairingErrorMessage(AppLocalizations l10n, String code) {
  switch (code) {
    case 'invalid_code':
      return l10n.pairingInvalidCode;
    case 'expired':
      return l10n.pairingExpired;
    case 'own_code':
      return l10n.pairingOwnCode;
    case 'already_paired':
      return l10n.pairingAlreadyPaired;
    case 'currency_mismatch':
      return l10n.pairingCurrencyMismatch;
    case 'sync_incomplete':
      return l10n.pairingSyncIncomplete;
    case 'no_active_partnership':
    case 'not_authenticated':
      return l10n.genericError;
    default:
      return l10n.pairingUnknownError;
  }
}
