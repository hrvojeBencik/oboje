import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/categories_cubit.dart';
import '../widgets/categories_body.dart';
import '../widgets/category_dialogs.dart';

/// Categories management screen, reached from Settings' "Categories"
/// row (spec Task 4): back chevron, title, "+" add action, then
/// [CategoriesBody].
@RoutePage()
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CategoriesCubit>(
      create: (_) => getIt<CategoriesCubit>()..start(),
      child: const _CategoriesScaffold(),
    );
  }
}

class _CategoriesScaffold extends StatelessWidget {
  const _CategoriesScaffold();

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
                      l10n.categoriesTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.heading,
                    ),
                  ),
                  SizedBox(
                    width: AppSizes.tapTarget,
                    height: AppSizes.tapTarget,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.add),
                      onPressed: () => showAddCategoryDialog(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.s8),
              const Expanded(child: CategoriesBody()),
            ],
          ),
        ),
      ),
    );
  }
}
