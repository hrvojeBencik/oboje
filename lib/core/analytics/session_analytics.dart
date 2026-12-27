import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../features/session/presentation/bloc/session_cubit.dart';
import '../../features/session/presentation/bloc/session_state.dart';
import '../attribution/install_attribution.dart';
import '../plus/plus_access.dart';
import 'analytics.dart';

/// Records where the session lands once per app run
/// ([AnalyticsEvent.sessionResolved]), so the dashboard can tell paired
/// couples from people on their own, and how many are on Plus.
@lazySingleton
class SessionAnalytics {
  SessionAnalytics(this._session, this._plus, this._attribution);

  final SessionCubit _session;
  final PlusAccess _plus;
  final InstallAttribution _attribution;

  /// How long the session signal waits for the install source on a first
  /// launch, so it can carry `installSource`. Later launches load it from a
  /// file almost at once.
  static const Duration attributionWait = Duration(seconds: 3);
  StreamSubscription<SessionState>? _sub;
  bool _reported = false;

  void start() {
    if (_sub != null) return;
    _onState(_session.state);
    _sub = _session.stream.listen(_onState);
  }

  void _onState(SessionState state) {
    if (_reported) return;
    final String? name = switch (state) {
      SessionLoading() => null,
      SessionSignedOut() => 'signed_out',
      SessionOffline() => 'offline',
      SessionNeedsProfile() => 'needs_profile',
      SessionSettingUp() => 'setting_up',
      SessionInvite() => 'invite',
      SessionGuestData() => 'guest_data',
      SessionReady() => 'ready',
    };
    if (name == null) return;
    _reported = true;
    final Map<String, Object?> props = <String, Object?>{
      'state': name,
      if (state is SessionReady) ...<String, Object?>{
        'plus': _plus.isPlus,
        'solo': state.isSolo,
        'guest': state.isGuest,
      },
    };
    unawaited(_send(props));
    unawaited(_sub?.cancel());
    _sub = null;
  }

  Future<void> _send(Map<String, Object?> props) async {
    try {
      await _attribution.ready.timeout(attributionWait);
    } on TimeoutException {
      // Send without the source rather than not at all.
    }
    Analytics.track(AnalyticsEvent.sessionResolved, props: props);
  }
}
