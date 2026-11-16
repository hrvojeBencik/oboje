import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../bloc/recurring_cubit.dart';
import '../widgets/recurring_add_button.dart';
import '../widgets/recurring_body.dart';

/// Recurring rules screen, reached from `FinanceHeader`'s overflow menu
/// (spec Task 4): back chevron, title, "+" action, then [RecurringBody].
@RoutePage()
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<RecurringCubit>(
      create: (_) => getIt<RecurringCubit>()..start(),
      child: const _RecurringScaffold(),
    );
  }
}

class _RecurringScaffold extends StatelessWidget {
  const _RecurringScaffold();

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
                  IconButton(
                    onPressed: () => context.router.maybePop(),
                    icon: Icon(Icons.chevron_left, color: context.colors.text),
                  ),
                  Expanded(
                    child: Text(
                      l10n.recurringTitle,
                      textAlign: TextAlign.center,
                      style: context.textStyles.heading,
                    ),
                  ),
                  const RecurringAddButton(),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              const Expanded(child: RecurringBody()),
            ],
          ),
        ),
      ),
    );
  }
}
