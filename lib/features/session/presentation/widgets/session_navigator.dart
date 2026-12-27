import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../pairing/domain/entities/partnership.dart';
import '../bloc/session_cubit.dart';
import '../partner_joined_announcer.dart';
import '../bloc/session_state.dart';

/// The single place navigation is decided from [SessionCubit]. Wraps
/// `MaterialApp.router`'s child in `app.dart`: on every [SessionState]
/// change it replaces the whole route stack with the one screen for that
/// state, unless the stack already starts with it (screens pushed on top
/// of it stay).
///
/// [SplashScreen] does not navigate itself; the first `replaceAll` away
/// from it happens here, the first time a state other than
/// [SessionLoading]/[SessionOffline] arrives — both map to `null` (stay
/// put), so a device with nothing mirrored locally yet and no network
/// stays on Splash instead of bouncing to a route it can't back up with
/// data. [SessionCubit.start] is called once from `main.dart`, right after
/// DI is configured, before [runApp].
///
/// One exception to "leave what is open alone": when the user's space
/// changes to another one (joined their partner's, or left a partner), or
/// their partner joins their solo space, the stack is rebuilt from scratch
/// so every screen reads the new situation. A partner joining also gets a
/// short toast ([PartnerJoinedAnnouncer]); so does the partner deleting
/// their account, after which the user keeps the shared space as their own.
class SessionNavigator extends StatefulWidget {
  const SessionNavigator({required this.child, super.key});

  final Widget child;

  @override
  State<SessionNavigator> createState() => _SessionNavigatorState();
}

class _SessionNavigatorState extends State<SessionNavigator> {
  late SessionState _previous = getIt<SessionCubit>().state;

  @override
  void initState() {
    super.initState();
    // The listener below only sees changes. `SessionCubit.start` runs
    // before `runApp`, and on a fast launch with local data the session
    // can already be settled by the first frame; without this the app
    // would stay on Splash with nothing left to trigger the move.
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyCurrentState(0));
  }

  /// Applies the session state that was already there when this widget
  /// mounted, once the router has pushed its initial route (it has not on
  /// the very first frame). Gives up after a few frames.
  void _applyCurrentState(int attempt) {
    if (!mounted) return;
    if (getIt<AppRouter>().stack.isEmpty) {
      if (attempt >= 10) return;
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => _applyCurrentState(attempt + 1))
        ..scheduleFrame();
      return;
    }
    _onState(getIt<SessionCubit>().state);
  }

  void _onState(SessionState state) {
    final SessionState previous = _previous;
    _previous = state;

    final PageRouteInfo? target = _targetRoute(state);
    if (target == null) return;

    final AppRouter router = getIt<AppRouter>();
    final String? previousSpace = _spaceKey(previous);
    final String? space = _spaceKey(state);
    if (previousSpace != null && space != null && previousSpace != space) {
      router.replaceAll([target], updateExistingRoutes: false);
      if (state is SessionReady && _partnerJoined(previous, state)) {
        unawaited(
          getIt<PartnerJoinedAnnouncer>().announce(
            state.partnership,
            state.user,
          ),
        );
      } else if (state is SessionReady && _partnerLeft(previous, state)) {
        // Same space, solo now: the partner deleted their account and the
        // user keeps everything. The stack is rebuilt so no screen still
        // shows the partner, and the user is told once.
        unawaited(
          getIt<PartnerJoinedAnnouncer>().announcePartnerLeft(
            (previous as SessionReady).partnership,
            state.user,
          ),
        );
      }
      return;
    }
    // Already in that part of the app: leave whatever is open on top of
    // it. A new `ready` (the session refreshed from the server on a cold
    // start, the partner joined the space) would otherwise close the list
    // a widget just opened (issue #3) or any screen in use.
    if (router.stack.firstOrNull?.name == target.routeName) return;
    router.replaceAll([target]);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>.value(
      value: getIt<SessionCubit>(),
      child: BlocListener<SessionCubit, SessionState>(
        listener: (context, state) => _onState(state),
        child: widget.child,
      ),
    );
  }
}

/// Identifies the space [state] is in, and whether it is still solo, if
/// any: another key means every open screen is stale.
String? _spaceKey(SessionState state) => switch (state) {
  SessionReady(:final Partnership partnership) ||
  SessionInvite(
    :final Partnership partnership,
  ) => '${partnership.id}/${partnership.isSolo}',
  _ => null,
};

/// Whether [current] is [previous]'s own solo space with a partner in it.
bool _partnerJoined(SessionState previous, SessionReady current) {
  final Partnership? before = switch (previous) {
    SessionReady(:final Partnership partnership) ||
    SessionInvite(:final Partnership partnership) => partnership,
    _ => null,
  };
  return before != null &&
      before.id == current.partnership.id &&
      before.isSolo &&
      !current.partnership.isSolo;
}

/// Whether [current] is [previous]'s shared space that lost its partner
/// (same id, now solo). Disconnecting archives the space instead, which is
/// another space for the session, so this only happens when the partner
/// deleted their account.
bool _partnerLeft(SessionState previous, SessionReady current) =>
    previous is SessionReady &&
    previous.partnership.id == current.partnership.id &&
    !previous.partnership.isSolo &&
    current.partnership.isSolo;

PageRouteInfo? _targetRoute(SessionState state) => switch (state) {
  SessionLoading() => null,
  // Nothing mirrored locally yet and the remote read hasn't answered:
  // stay on Splash, which shows its own offline message/retry action.
  SessionOffline() => null,
  SessionSignedOut() => const WelcomeRoute(),
  SessionNeedsProfile() => const ProfileSetupRoute(),
  // Creating the user's space takes a moment: back to the splash screen.
  SessionSettingUp() => const SplashRoute(),
  SessionInvite() => PairingRoute(firstRun: true),
  SessionGuestData() => const GuestDataRoute(),
  SessionReady() => const HomeShellRoute(),
};
