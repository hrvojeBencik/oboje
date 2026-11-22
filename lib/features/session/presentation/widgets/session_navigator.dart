import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../pairing/presentation/bloc/pairing_cubit.dart';
import '../bloc/session_cubit.dart';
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
/// One exception: when the code creator's partner joins, the move from
/// the pairing screen to Home waits [PairingCubit.connectedHold] so the
/// "connected" celebration on that screen can play.
class SessionNavigator extends StatefulWidget {
  const SessionNavigator({required this.child, super.key});

  final Widget child;

  @override
  State<SessionNavigator> createState() => _SessionNavigatorState();
}

class _SessionNavigatorState extends State<SessionNavigator> {
  late SessionState _previous = getIt<SessionCubit>().state;
  Timer? _holdTimer;
  String? _heldRouteName;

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

  @override
  void dispose() {
    _holdTimer?.cancel();
    _holdTimer = null;
    super.dispose();
  }

  void _onState(SessionState state) {
    final SessionState previous = _previous;
    _previous = state;

    final PageRouteInfo? target = _targetRoute(state);
    if (target == null) return;
    // A repeat of the state already being held keeps the hold running.
    if (_holdTimer != null && _heldRouteName == target.routeName) return;
    _holdTimer?.cancel();
    _holdTimer = null;

    final AppRouter router = getIt<AppRouter>();
    // Already in that part of the app: leave whatever is open on top of
    // it. A new `ready` (the session refreshed from the server on a cold
    // start, the partner changed the partnership) would otherwise close
    // the list a widget just opened (issue #3) or any screen in use.
    if (router.stack.firstOrNull?.name == target.routeName) return;

    if (_isCreatorConnected(previous, state)) {
      _heldRouteName = target.routeName;
      _holdTimer = Timer(PairingCubit.connectedHold, () {
        _holdTimer = null;
        _heldRouteName = null;
        getIt<AppRouter>().replaceAll([target]);
      });
      return;
    }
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

/// True for the transition a code creator makes when their partner joins:
/// they were waiting on their own pending partnership (on the pairing
/// screen) and are now paired. A joiner never has a pending partnership,
/// so they keep the immediate move.
bool _isCreatorConnected(SessionState previous, SessionState current) {
  return previous is SessionNeedsPartner &&
      previous.pending != null &&
      current is SessionReady &&
      getIt<AppRouter>().current.name == PairingRoute.name;
}

PageRouteInfo? _targetRoute(SessionState state) => switch (state) {
  SessionLoading() => null,
  // Nothing mirrored locally yet and the remote read hasn't answered:
  // stay on Splash, which shows its own offline message/retry action.
  SessionOffline() => null,
  SessionSignedOut() => const WelcomeRoute(),
  SessionNeedsProfile() => const ProfileSetupRoute(),
  SessionNeedsPartner() => const PairingRoute(),
  SessionReady() => const HomeShellRoute(),
};
