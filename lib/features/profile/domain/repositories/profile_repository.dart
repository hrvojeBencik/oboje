import '../entities/profile.dart';

/// Contract for reading and updating profile rows. Implemented by
/// [SupabaseProfileRepository](../../data/repositories/supabase_profile_repository.dart)
/// in M2; tests may provide a fake.
abstract class ProfileRepository {
  /// Emits the caller's own profile, live, or `null` if it has not been
  /// created yet.
  Stream<Profile?> watchMine();

  Future<Profile?> getMine();

  /// Writes [name] to the caller's profile (local-first: via Drift, so the
  /// sync engine's outbox carries it to Supabase).
  Future<void> updateDisplayName(String name);

  /// The other user on [partnershipId], if any.
  Future<Profile?> getPartner(String partnershipId);
}
