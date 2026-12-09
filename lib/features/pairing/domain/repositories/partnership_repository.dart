import '../entities/partnership.dart';

/// Thrown by [PartnershipRepository] methods when a pairing RPC rejects the
/// call. [code] is one of the `raise` message strings used by
/// `create_partnership` / `join_partnership` / `refresh_invite_code` /
/// `disconnect_partnership` (`invalid_code`, `expired`, `own_code`,
/// `already_paired`, `already_has_partnership`, `no_active_partnership`,
/// `no_pending_partnership`, `currency_mismatch`, `not_authenticated`,
/// `code_generation_failed`, `invalid_currency`, `invalid_budget`, `offline`), `sync_incomplete`
/// (raised on the device when unsynced data could not be sent before
/// joining), or `'unknown'` for anything unrecognized.
class PairingFailure implements Exception {
  const PairingFailure(this.code);

  final String code;

  @override
  String toString() => 'PairingFailure($code)';
}

/// Contract for creating, joining and leaving a partnership. A freshly
/// created partnership is a solo space until a partner joins it. Implemented by
/// [SupabasePartnershipRepository](../../data/repositories/supabase_partnership_repository.dart)
/// in M2; tests may provide a fake.
abstract class PartnershipRepository {
  /// Emits the caller's pending-or-active partnership, live, or `null` when
  /// they have none. Archived partnerships are excluded.
  Stream<Partnership?> watchCurrent();

  Future<Partnership> create({required String currency});

  /// Joins the partnership behind [code]. A solo space of the caller's own
  /// is archived; with [bringData] everything in it moves into the joined
  /// partnership first (the caller's outbox must have been flushed). Throws
  /// `currency_mismatch` when money would have to change currency.
  Future<Partnership> join(String code, {bool bringData = false});

  /// Issues a new code, valid for 24 hours, for the caller's solo space.
  Future<Partnership> refreshInviteCode();

  Future<void> disconnect();

  /// Changes the active partnership's currency for both partners (online
  /// only). Throws [PairingFailure] with `offline` when the server cannot
  /// be reached, `invalid_currency` or `no_active_partnership` otherwise.
  Future<void> setCurrency(String currency);

  /// Sets or clears (`cents == null`) the partnership's monthly spending
  /// limit in minor units for both partners (online only). Throws
  /// [PairingFailure] with `offline` when the server cannot be reached,
  /// `invalid_budget` or `no_active_partnership` otherwise.
  Future<void> setMonthlyBudget(int? cents);
}
