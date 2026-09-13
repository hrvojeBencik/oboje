import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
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
          padding: const EdgeInsets.all(AppSizes.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => context.router.maybePop(),
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l10n.recurringTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading,
                    ),
                  ),
                  const RecurringAddButton(),
                ],
              ),
              const SizedBox(height: AppSizes.s8),
              const Expanded(child: RecurringBody()),
            ],
          ),
        ),
      ),
    );
  }
}
