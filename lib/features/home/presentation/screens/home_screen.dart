import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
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
    return BlocProvider<HomeCubit>(
      create: (_) => getIt<HomeCubit>()..start(),
      child: const _HomeScaffold(),
    );
  }
}

class _HomeScaffold extends StatelessWidget {
  const _HomeScaffold();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tabHome,
                      style: context.textStyles.display,
                    ),
                  ),
                  SizedBox(
                    width: AppSizing.tapTarget,
                    height: AppSizing.tapTarget,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () =>
                          context.router.push(const SettingsRoute()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space4),
              const Expanded(child: HomeBody()),
            ],
          ),
        ),
      ),
    );
  }
}
