import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_scroll_view.dart';
import '../../../finance/presentation/widgets/goal_celebration_listener.dart';
import '../../../recap/presentation/bloc/recap_card_cubit.dart';
import '../bloc/home_cubit.dart';
import '../widgets/home_body.dart';

/// Home tab: a dashboard summarising the partnership per `Main.dc.html`
/// (partner strip, countdown, active lists, this month, upcoming) — see
/// `HomeBody` (../widgets/home_body.dart) for the sections themselves and
/// the shared empty state.
@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HomeCubit>(create: (_) => getIt<HomeCubit>()..start()),
        BlocProvider<RecapCardCubit>(
          create: (_) => getIt<RecapCardCubit>()..load(),
        ),
      ],
      child: const GoalCelebrationListener(
        child: _MonthRefresher(child: _HomeScaffold()),
      ),
    );
  }
}

/// Tells [HomeCubit] and [RecapCardCubit] when the app comes back, so a new
/// calendar month replaces last month's spend on the hero and refreshes
/// monthly recap eligibility.
class _MonthRefresher extends StatefulWidget {
  const _MonthRefresher({required this.child});

  final Widget child;

  @override
  State<_MonthRefresher> createState() => _MonthRefresherState();
}

class _MonthRefresherState extends State<_MonthRefresher> {
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: () {
        context.read<HomeCubit>().refreshMonth();
        unawaited(context.read<RecapCardCubit>().load());
      },
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _HomeScaffold extends StatelessWidget {
  const _HomeScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppLargeTitleScrollView(
        title: l10n.tabHome,
        actions: [
          SizedBox(
            width: AppSizing.tapTarget,
            height: AppSizing.tapTarget,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.router.push(const SettingsRoute()),
            ),
          ),
        ],
        slivers: const [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.space4,
              AppSpacing.space2,
              AppSpacing.space4,
              AppSpacing.space4,
            ),
            sliver: HomeBody(),
          ),
        ],
      ),
    );
  }
}
