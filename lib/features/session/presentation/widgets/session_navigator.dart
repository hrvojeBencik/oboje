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
class SessionNavigator extends StatelessWidget {
  const SessionNavigator({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SessionCubit>.value(
      value: getIt<SessionCubit>(),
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
        child: child,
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
