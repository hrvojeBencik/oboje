import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:sentry_flutter/sentry_flutter.dart';

import 'core/analytics/analytics.dart';
import 'core/di/injection.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/router/app_router.dart';
import 'core/router/root_navigator.dart';
import 'core/session/currency_scope.dart';
import 'core/session/solo_scope.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_mode_cubit.dart';
import 'features/profile/data/avatar_directory.dart';
import 'features/session/presentation/widgets/session_navigator.dart';
import 'shared/widgets/avatar_scope.dart';

/// Root widget: wires the router, theme and localization delegates.
/// The theme follows the device unless the user picked Light or Dark in
/// Settings ([ThemeModeCubit]); likewise the language ([LocaleCubit]).
/// [SessionNavigator] is the single place that reacts to `SessionCubit`
/// and redirects the router accordingly.
class ObojeApp extends StatelessWidget {
  const ObojeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return SessionNavigator(
      child: BlocBuilder<LocaleCubit, Locale?>(
        bloc: getIt<LocaleCubit>(),
        builder: (BuildContext context, Locale? locale) =>
            BlocBuilder<ThemeModeCubit, ThemeMode>(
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
                        // Pulse screen views (routes and home tabs); empty
                        // when analytics is off.
                        ...Analytics.navigatorObservers(),
                      ],
                    ),
                    theme: AppTheme.light,
                    darkTheme: AppTheme.dark,
                    themeMode: themeMode,
                    themeAnimationDuration: AppTheme.themeAnimationDuration,
                    themeAnimationCurve: AppTheme.themeAnimationCurve,
                    localizationsDelegates:
                        AppLocalizations.localizationsDelegates,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localeListResolutionCallback: resolveAppLocale,
                    // null follows the phone language (hr on a Croatian phone,
                    // en otherwise); a choice from Settings overrides it.
                    locale: locale,
                    builder: (BuildContext context, Widget? child) {
                      // Dates built without an explicit locale (`DateFormat('d MMM')`)
                      // follow the language the app is showing, also after a
                      // switch in Settings.
                      Intl.defaultLocale = Localizations.localeOf(context)
                          .toString();
                      // Status bar icons follow the theme on every screen
                      // (no AppBars set them); the splash screen's own
                      // AnnotatedRegion (white on cobalt) overrides this
                      // only while it is shown.
                      final bool dark =
                          Theme.of(context).brightness == Brightness.dark;
                      return AnnotatedRegion<SystemUiOverlayStyle>(
                        value: dark
                            ? SystemUiOverlayStyle.light
                            : SystemUiOverlayStyle.dark,
                        child: AvatarScope(
                          images: getIt<AvatarDirectory>(),
                          child: CurrencyScope(
                            child: SoloScope(
                              // Pulse App Control: a required/suggested
                              // update or maintenance set in the Pulse
                              // portal shows above the app. Passes [child]
                              // through when analytics is off.
                              child: Analytics.controlBuilder(
                                context,
                                child ?? const SizedBox.shrink(),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    debugShowCheckedModeBanner: false,
                  ),
            ),
      ),
    );
  }
}
