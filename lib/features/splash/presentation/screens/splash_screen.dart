import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../session/presentation/widgets/session_navigator.dart';

/// First screen shown on launch. `SessionNavigator` (in `app.dart`)
/// replaces this with the right screen as soon as `SessionCubit` reports
/// its first non-loading state — that is the only navigation path in a
/// real run, where `SessionCubit` is always resolvable.
///
/// The fallback below only fires if `SessionCubit` cannot be resolved at
/// all (its dependency graph needs a live `SupabaseClient`, unavailable
/// to a widget test that pumps `TwogetherApp` directly without calling
/// `main()`/`Supabase.initialize`, e.g. `home_shell_test.dart`): without
/// it such a test would be stuck on this screen forever.
@RoutePage()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    if (SessionNavigator.hasSession) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.router.replace(const HomeShellRoute());
    });
  }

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
