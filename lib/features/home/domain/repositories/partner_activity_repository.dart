import '../partner_activity.dart';

/// Read-only source of the partner's recent actions for the active
/// partnership, derived from already-synced local data (no network).
/// Every stream is bounded in the query itself: rows created at or after
/// `since`, newest first, at most `limit`; soft-deleted rows and rows not
/// created by the current partner (own rows, former partners) are never
/// returned. Implemented by
/// [DriftPartnerActivityRepository](../../data/drift_partner_activity_repository.dart).
abstract class PartnerActivityRepository {
  /// One [PartnerActivity] (count 1) per item the partner added.
  Stream<List<PartnerActivity>> watchItemsAdded(
    DateTime since, {
    required int limit,
  });

  /// One per item the partner ticked, by `checked_at`; items that are
  /// unchecked again are not returned.
  Stream<List<PartnerActivity>> watchItemsChecked(
    DateTime since, {
    required int limit,
  });

  /// One per expense the partner logged by hand.
  Stream<List<PartnerActivity>> watchExpensesLogged(
    DateTime since, {
    required int limit,
  });

  /// One per event the partner added.
  Stream<List<PartnerActivity>> watchEventsAdded(
    DateTime since, {
    required int limit,
  });

  /// One per thank-you the partner sent to the signed-in user.
  Stream<List<PartnerActivity>> watchThanksReceived(
    DateTime since, {
    required int limit,
  });

  /// Keys (`thanksKey`) of everything the signed-in user already thanked the
  /// partner for, so rows can show "Thanked".
  Stream<Set<String>> watchThankedKeys();
}
