import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Lists tab. Shows the shared lists once Task 5/M1 land; for M0 it is a
/// header plus an empty-state placeholder.
@RoutePage()
class ListsScreen extends StatelessWidget {
  const ListsScreen({super.key});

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
                  Expanded(
                    child: Text(l10n.tabLists, style: AppTextStyles.title),
                  ),
                  const SizedBox(width: AppSizes.tapTarget),
                ],
              ),
              const SizedBox(height: AppSizes.s24),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.emptyListsTitle, style: AppTextStyles.heading),
                      const SizedBox(height: AppSizes.s8),
                      Text(l10n.emptyListsBody, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
