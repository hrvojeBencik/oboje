import 'dart:typed_data';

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

  /// Makes [jpeg] (already square and downsized, see
  /// `AvatarImageProcessor`) the caller's profile photo, replacing and
  /// deleting the previous one. Throws if the upload or the write fails, in
  /// which case the previous photo stays.
  Future<void> setAvatar(Uint8List jpeg);

  /// Clears the caller's profile photo and deletes its file.
  Future<void> removeAvatar();

  /// The other user on [partnershipId], if any.
  Future<Profile?> getPartner(String partnershipId);

  /// Emits [userId]'s profile (the partner's), live, mirroring every row
  /// into Drift so screens that read names locally see it right after
  /// pairing and after a rename. `null` when the row is not visible.
  Stream<Profile?> watchUser(String userId);
}
