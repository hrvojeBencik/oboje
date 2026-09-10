import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_section_header.dart';

/// Home tab. Becomes a dashboard in a later milestone; for M0 it shows the
/// shared header row and an empty state.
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
              AppSectionHeader(title: l10n.tabHome),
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
