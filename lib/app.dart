import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/di/injection.dart';
import 'core/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/router/root_navigator.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_cubit.dart';
import 'features/session/presentation/widgets/session_navigator.dart';

/// Root widget: wires the router, theme and localization delegates.
/// The theme follows the device unless the user picked Light or Dark in
/// Settings ([ThemeModeCubit]).
/// [SessionNavigator] is the single place that reacts to `SessionCubit`
/// and redirects the router accordingly.
class TwogetherApp extends StatelessWidget {
  const TwogetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SessionNavigator(
      child: BlocBuilder<ThemeModeCubit, ThemeMode>(
        bloc: getIt<ThemeModeCubit>(),
        builder: (BuildContext context, ThemeMode themeMode) =>
            MaterialApp.router(
              // Registers `RootNavigator.observer` on the root navigator and
              // every nested one (auto_route calls this builder again for each
              // nested `AutoRouter`/`AutoTabsRouter`), so
              // `PurchaseToExpenseBridge` can tell whether a modal bottom sheet
              // or dialog is open anywhere in the app before showing its
              // SnackBar — see `PopupRouteObserver`'s doc.
              routerConfig: getIt<AppRouter>().config(
                navigatorObservers: () => [
                  getIt<RootNavigator>().observer,
                  // Screen transactions and TTID; a no-op until
                  // `SentryFlutter.init` has run (no DSN, tests).
                  SentryNavigatorObserver(),
                ],
              ),
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              themeAnimationDuration: AppTheme.themeAnimationDuration,
              themeAnimationCurve: AppTheme.themeAnimationCurve,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              debugShowCheckedModeBanner: false,
            ),
      ),
    );
  }
}
