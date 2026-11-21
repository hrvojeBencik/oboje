import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/profile/domain/entities/profile.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';

/// In-memory [ProfileRepository] for [Environment.test]: tests drive it
/// via [setProfile] instead of Supabase. `prod` uses
/// `SupabaseProfileRepository` instead (see
/// `features/profile/data/repositories/supabase_profile_repository.dart`).
@LazySingleton(as: ProfileRepository, env: [Environment.test])
class FakeProfileRepository implements ProfileRepository {
  Profile? _profile;
  final StreamController<Profile?> _controller =
      StreamController<Profile?>.broadcast();

  /// Sets the caller's own profile and notifies [watchMine] listeners.
  void setProfile(Profile? profile) {
    _profile = profile;
    _controller.add(profile);
  }

  @override
  Stream<Profile?> watchMine() async* {
    yield _profile;
    yield* _controller.stream;
  }

  @override
  Future<Profile?> getMine() async => _profile;

  @override
  Future<void> updateDisplayName(String name) async {
    final Profile? current = _profile;
    setProfile(
      current == null
          ? Profile(userId: 'test-user', displayName: name)
          : current.copyWith(displayName: name),
    );
  }

  @override
  Future<Profile?> getPartner(String partnershipId) async => null;

  @override
  Stream<Profile?> watchUser(String userId) => const Stream<Profile?>.empty();
}
