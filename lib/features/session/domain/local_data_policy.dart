/// Decides when the local database (which includes the outbox of changes
/// not yet synced) may be wiped. Pure, so the rules are unit-testable.
library;

/// Whether the local database should be cleared when the auth session
/// ends.
///
/// A sign-out the user chose has already been confirmed (the confirmation
/// dialog tells them how many changes will be lost), so it always wipes.
/// An involuntary end of session (expiry) must never destroy changes that
/// have not reached the server: it wipes only when nothing is pending.
bool shouldWipeOnSessionEnd({
  required bool userInitiated,
  required int pendingChanges,
}) => userInitiated || pendingChanges == 0;

/// Whether the local database belongs to someone other than
/// [signedInUserId] and must be wiped before that user can use the app.
///
/// [ownerUserId] is the user the retained data was recorded for. It is
/// `null` only for data that predates owner tracking; that data was always
/// wiped on sign-out, so it can only belong to the session still in
/// progress and is adopted by the signed-in user.
bool shouldWipeForSignIn({
  required String? ownerUserId,
  required String signedInUserId,
}) => ownerUserId != null && ownerUserId != signedInUserId;
