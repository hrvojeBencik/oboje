import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';

/// The signed-in user, as reduced from a Supabase [User] session.
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    String? displayName,

    /// An https URL of the photo the sign-in provider (Google) has for the
    /// account, or `null`.
    String? avatarUrl,

    /// Someone using Oboje without an account: the id was made on this
    /// device and nothing of theirs is sent to the server.
    @Default(false) bool isGuest,
  }) = _AuthUser;
}
