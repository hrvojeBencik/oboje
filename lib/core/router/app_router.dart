import 'package:auto_route/auto_route.dart';

import 'app_router.gr.dart';

export 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: WelcomeRoute.page),
    AutoRoute(page: EmailAuthRoute.page),
    AutoRoute(page: ProfileSetupRoute.page),
    AutoRoute(page: PairingRoute.page),
    AutoRoute(page: SettingsRoute.page),
    AutoRoute(page: ListDetailRoute.page),
    AutoRoute(
      page: HomeShellRoute.page,
      children: [
        AutoRoute(page: HomeRoute.page, initial: true),
        AutoRoute(page: ListsRoute.page),
        AutoRoute(page: FinanceRoute.page),
        AutoRoute(page: CalendarRoute.page),
      ],
    ),
  ];
}
