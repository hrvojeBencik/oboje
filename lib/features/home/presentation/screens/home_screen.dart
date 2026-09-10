import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Home tab. Becomes a dashboard in a later milestone; for M0 it is a
/// header-only placeholder.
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
                  Expanded(
                    child: Text(l10n.tabHome, style: AppTextStyles.title),
                  ),
                  const SizedBox(width: AppSizes.tapTarget),
                ],
              ),
              const SizedBox(height: AppSizes.s24),
              Expanded(
                child: Center(
                  child: Text('Coming soon', style: AppTextStyles.body),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
