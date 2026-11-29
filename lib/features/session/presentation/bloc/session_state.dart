import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../auth/domain/entities/auth_user.dart';
import '../../../pairing/domain/entities/partnership.dart';

part 'session_state.freezed.dart';

/// Which screen the app should be showing right now, decided by
/// [SessionCubit] from [AuthRepository.authState] plus the profile and
/// partnership streams. [SessionNavigator] maps each variant onto a route
/// and calls `router.replaceAll`.
@freezed
sealed class SessionState with _$SessionState {
  /// The very first state, until the first [AuthRepository.authState]
  /// event arrives. No navigation happens while in this state.
  const factory SessionState.loading() = SessionLoading;

  /// No signed-in user. The local database has been wiped, unless the
  /// session expired with unsynced changes, in which case it is kept for
  /// the same user to sign back into (see `local_data_policy.dart`).
  const factory SessionState.signedOut() = SessionSignedOut;

  /// Signed in, but nothing is mirrored locally yet (first launch on this
  /// device) and the remote profile/partnership read has failed or not
  /// answered within [SessionCubit.remoteTimeout]. `SplashScreen` stays up
  /// and shows a "Can't reach the server" message with a retry action
  /// ([SessionCubit.retry]). Once a remote read succeeds, this advances to
  /// whichever of [needsProfile] / [settingUp] / [ready] it implies.
  const factory SessionState.offline(AuthUser user) = SessionOffline;

  /// Signed in, but the profile has no display name yet.
  const factory SessionState.needsProfile(AuthUser user) = SessionNeedsProfile;

  /// Signed in with a profile, but the user has no space yet: the solo space
  /// every user starts in is being created (right after the profile was
  /// saved, or after leaving a partner). `SplashScreen` stays up for the
  /// moment this takes.
  const factory SessionState.settingUp(AuthUser user) = SessionSettingUp;

  /// First run only: the profile was just saved and the solo [partnership]
  /// exists. The optional invite step is shown before Home; it ends with
  /// [SessionCubit.completeInviteStep] (or the partner joining, which goes
  /// straight to [ready]). Sync is already running.
  const factory SessionState.invite(AuthUser user, Partnership partnership) =
      SessionInvite;

  /// Signed in, profiled, in a space: solo ([Partnership.isSolo]) or shared
  /// with a partner. [SyncEngine.start] has been called (once) for
  /// [partnership.id].
  const factory SessionState.ready(AuthUser user, Partnership partnership) =
      SessionReady;
}

extension SessionReadyX on SessionReady {
  /// Whether the user is on their own: no partner has joined the space yet.
  bool get isSolo => partnership.isSolo;
}
