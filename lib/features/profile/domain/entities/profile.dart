import 'package:freezed_annotation/freezed_annotation.dart';

part 'profile.freezed.dart';

/// One user's profile row (not partnership-scoped).
@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String userId,
    required String displayName,
    String? avatarUrl,
    String? currentPartnershipId,
  }) = _Profile;
}
