import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// First screen shown on launch. `SessionNavigator` (in `app.dart`)
/// replaces this with the right screen as soon as `SessionCubit` reports
/// its first non-loading state — `SessionCubit.start` is called once from
/// `main.dart`, right after DI is configured, before `runApp`.
@RoutePage()
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Text(
          'Twogether',
          style: AppTextStyles.display.copyWith(color: AppColors.accent),
        ),
      ),
    );
  }
}
