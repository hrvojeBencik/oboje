import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_skeleton.dart';
import '../bloc/checkin_cubit.dart';
import '../widgets/checkin_flow.dart';

/// The weekly check-in: a full-screen, skippable, story-like look back at the
/// week and ahead to the next. Everything is computed locally.
@RoutePage()
class WeeklyCheckinScreen extends StatelessWidget {
  const WeeklyCheckinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckinCubit>(
      create: (_) => getIt<CheckinCubit>()..load(),
      child: const _CheckinScaffold(),
    );
  }
}

class _CheckinScaffold extends StatelessWidget {
  const _CheckinScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.bg,
      body: BlocBuilder<CheckinCubit, CheckinState>(
        builder: (BuildContext context, CheckinState state) {
          return AnimatedSwitcher(
            duration: context.motion(AppMotion.durationBase),
            child: switch (state) {
              CheckinLoading() => const SafeArea(
                key: ValueKey<String>('loading'),
                child: AppSkeletonList(),
              ),
              CheckinFailed() => SafeArea(
                key: const ValueKey<String>('failed'),
                child: _Failed(),
              ),
              CheckinReady(:final summary) => CheckinFlow(
                key: const ValueKey<String>('ready'),
                summary: summary,
                onFinished: () =>
                    unawaited(context.read<CheckinCubit>().finish()),
              ),
            },
          );
        },
      ),
    );
  }
}

class _Failed extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topLeft,
          child: IconButton(
            tooltip: AppLocalizations.of(context).closeLabel,
            icon: Icon(Icons.close, color: context.colors.textMuted),
            onPressed: () => context.router.maybePop(),
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space6),
            child: Text(
              AppLocalizations.of(context).checkinLoadError,
              key: const Key('checkinLoadError'),
              style: context.textStyles.body.copyWith(
                color: context.colors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
