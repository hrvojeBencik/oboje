import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../bloc/session_cubit.dart';
import '../bloc/session_state.dart';

/// The single place navigation is decided from [SessionCubit]. Wraps
/// `MaterialApp.router`'s child in `app.dart`: on every [SessionState]
/// change it replaces the whole route stack with the one screen for that
/// state, unless the top route is already there (`router.current.name`).
///
/// [SplashScreen] does not navigate itself; the first `replaceAll` away
/// from it happens here, the first time a non-[SessionLoading] state
/// arrives — [SessionCubit.start] is called once from `main.dart`, right
/// after DI is configured, before [runApp].
///
/// Resolving [SessionCubit] walks its whole dependency graph (auth /
/// profile / partnership repositories), which needs a live
/// `SupabaseClient` — unavailable to a widget test that pumps
/// [TwogetherApp] directly without ever calling `main()` (no
/// `Supabase.initialize`), such as `home_shell_test.dart`. When that
/// resolution fails, this renders [child] unmodified and lets
/// [SplashScreen]'s own defensive fallback take over instead of crashing
/// the widget tree.
class SessionNavigator extends StatefulWidget {
  const SessionNavigator({required this.child, super.key});

  final Widget child;

  /// Whether [SessionCubit] can currently be resolved from [getIt] without
  /// throwing. `SplashScreen` uses this to decide whether it needs its own
  /// fallback navigation (see the class doc).
  static bool get hasSession => resolveSessionCubit() != null;

  /// Resolves [SessionCubit] from [getIt], swallowing any error from
  /// constructing its dependency graph. Shared by [SessionNavigator] and
  /// `SplashScreen`'s fallback check.
  static SessionCubit? resolveSessionCubit() {
    if (!getIt.isRegistered<SessionCubit>()) return null;
    try {
      return getIt<SessionCubit>();
    } catch (_) {
      return null;
    }
  }

  @override
  State<SessionNavigator> createState() => _SessionNavigatorState();
}

class _SessionNavigatorState extends State<SessionNavigator> {
  late final SessionCubit? _cubit = SessionNavigator.resolveSessionCubit();

  @override
  Widget build(BuildContext context) {
    final SessionCubit? cubit = _cubit;
    if (cubit == null) return widget.child;

    return BlocProvider<SessionCubit>.value(
      value: cubit,
      child: BlocListener<SessionCubit, SessionState>(
        listenWhen: (previous, current) {
          final PageRouteInfo? target = _targetRoute(current);
          if (target == null) return false;
          return getIt<AppRouter>().current.name != target.routeName;
        },
        listener: (context, state) {
          final PageRouteInfo? target = _targetRoute(state);
          if (target != null) {
            getIt<AppRouter>().replaceAll([target]);
          }
        },
        child: widget.child,
      ),
    );
  }
}

PageRouteInfo? _targetRoute(SessionState state) => switch (state) {
  SessionLoading() => null,
  SessionSignedOut() => const WelcomeRoute(),
  SessionNeedsProfile() => const ProfileSetupRoute(),
  SessionNeedsPartner() => const PairingRoute(),
  SessionReady() => const HomeShellRoute(),
};
