import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_section_header.dart';

/// Home tab. Becomes a dashboard in a later milestone; for M0/M1 it shows
/// the shared header row (with a settings shortcut) and an empty state.
@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
                  Expanded(child: AppSectionHeader(title: l10n.tabHome)),
                  SizedBox(
                    width: AppSizes.tapTarget,
                    height: AppSizes.tapTarget,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () =>
                          context.router.push(const SettingsRoute()),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: AppEmptyState(
                  icon: const Icon(Icons.home_outlined),
                  title: l10n.emptyHomeTitle,
                  body: l10n.emptyHomeBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
