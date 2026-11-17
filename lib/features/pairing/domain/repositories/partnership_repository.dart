import '../entities/partnership.dart';

/// Thrown by [PartnershipRepository] methods when a pairing RPC rejects the
/// call. [code] is one of the `raise` message strings used by
/// `create_partnership` / `join_partnership` / `disconnect_partnership`
/// (`invalid_code`, `expired`, `own_code`, `already_paired`,
/// `already_has_partnership`, `no_active_partnership`, `not_authenticated`,
/// `code_generation_failed`, `invalid_currency`, `offline`), or `'unknown'` for anything unrecognized.
class PairingFailure implements Exception {
  const PairingFailure(this.code);

  final String code;

  @override
  String toString() => 'PairingFailure($code)';
}

/// Contract for creating, joining and leaving a partnership. Implemented by
/// [SupabasePartnershipRepository](../../data/repositories/supabase_partnership_repository.dart)
/// in M2; tests may provide a fake.
abstract class PartnershipRepository {
  /// Emits the caller's pending-or-active partnership, live, or `null` when
  /// they have none. Archived partnerships are excluded.
  Stream<Partnership?> watchCurrent();

  Future<Partnership> create({required String currency});

  Future<Partnership> join(String code);

  Future<void> disconnect();

  /// Changes the active partnership's currency for both partners (online
  /// only). Throws [PairingFailure] with `offline` when the server cannot
  /// be reached, `invalid_currency` or `no_active_partnership` otherwise.
  Future<void> setCurrency(String currency);
}
