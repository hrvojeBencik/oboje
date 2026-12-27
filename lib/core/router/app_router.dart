import 'package:auto_route/auto_route.dart';

import 'app_router.gr.dart';

export 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen,Route')
class AppRouter extends RootStackRouter {
  /// [navigatorKey] is `RootNavigator.navigatorKey`
  /// (../router/root_navigator.dart), wired in `RegisterModule` so
  /// singletons with no `BuildContext` of their own (e.g.
  /// `PurchaseToExpenseBridge`) can still reach one.
  AppRouter({super.navigatorKey});

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashRoute.page, initial: true),
    AutoRoute(page: WelcomeRoute.page),
    AutoRoute(page: EmailAuthRoute.page),
    AutoRoute(page: ProfileSetupRoute.page),
    AutoRoute(page: PairingRoute.page),
    AutoRoute(page: GuestAccountRoute.page),
    AutoRoute(page: GuestDataRoute.page),
    AutoRoute(page: OnboardingRoute.page),
    AutoRoute(page: SettingsRoute.page),
    AutoRoute(page: WhatsNewRoute.page),
    AutoRoute(page: RecapRoute.page, fullscreenDialog: true),
    AutoRoute(page: WeeklyCheckinRoute.page, fullscreenDialog: true),
    AutoRoute(page: ListDetailRoute.page),
    AutoRoute(page: ShoppingModeRoute.page, fullscreenDialog: true),
    AutoRoute(page: FundDetailRoute.page),
    AutoRoute(page: EventDetailRoute.page),
    AutoRoute(page: RecurringRoute.page),
    AutoRoute(page: CategoriesRoute.page),
    AutoRoute(page: SpendingOverviewRoute.page),
    AutoRoute(page: ReceiptsRoute.page),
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
