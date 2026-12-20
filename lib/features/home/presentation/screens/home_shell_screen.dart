import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/root_navigator.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../../core/theme/theme.dart';
import '../../../../features/calendar/data/phone_sync/phone_calendar_sync_service.dart';
import '../../../../features/calendar/presentation/selected_calendar_day.dart';
import '../../../../features/calendar/presentation/widgets/add_event_sheet.dart';
import '../../../../features/finance/domain/entities/transaction.dart';
import '../../../../features/finance/presentation/widgets/add_transaction_sheet.dart';
import '../../../../features/lists/presentation/widgets/quick_add_item_sheet.dart';
import '../../../../features/session/presentation/bloc/session_cubit.dart';
import '../../../../shared/widgets/app_sync_status_bar.dart';
import '../../../../shared/widgets/app_tab_bar.dart';
import '../../../onboarding/domain/first_run_gate.dart';
import '../../../push/presentation/widgets/push_primer.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../../../lists/domain/usecases/create_list_use_case.dart';
import '../../../shortcuts/data/deep_link_service.dart';
import '../../../shortcuts/domain/app_action_dispatcher.dart';
import '../../../whats_new/domain/entities/whats_new_release.dart';
import '../../../whats_new/domain/whats_new_gate.dart';
import '../../../whats_new/presentation/widgets/whats_new_sheet.dart';
import '../../../../core/db/converters.dart' show ListType;
import '../widgets/quick_add_sheet.dart';
import '../../../../shared/widgets/app_snack_bar.dart';
import '../../../../core/analytics/analytics.dart';

/// Opens the quick-add sheet, then chains into `AddTransactionSheet` or
/// `QuickAddItemSheet` depending on which shortcut was tapped.
Future<void> _openQuickAdd(
  BuildContext context,
  ValueNotifier<bool> sheetOpen, {
  DateTime? calendarDay,
}) async {
  sheetOpen.value = true;
  final QuickAddAction? action = await showQuickAddSheet(context);
  sheetOpen.value = false;
  if (!context.mounted) return;
  switch (action) {
    case QuickAddAction.expense:
      final Transaction? transaction = await showAddTransactionSheet(context);
      if (transaction != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppSnackBarContent(
              message: AppLocalizations.of(context).transactionSaved,
              confirm: true,
            ),
          ),
        );
      }
    case QuickAddAction.listItem:
      await showQuickAddItemSheet(context);
    case QuickAddAction.event:
      await showAddEventSheet(context, initialDay: calendarDay);
    case null:
      break;
  }
}

/// Tab shell hosting Home, Lists, Money and Calendar behind [AppTabBar],
/// whose plus button opens the quick-add sheet (and turns into a close
/// mark while it is open). Tab content cross-fades in `duration-base`.
@RoutePage()
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  final ValueNotifier<bool> _quickAddOpen = ValueNotifier<bool>(false);

  /// The Calendar tab's index.
  static const int _calendarTab = 3;
  TabsRouter? _tabs;
  int? _tabIndex;

  /// Follows [tabs] so opening the Calendar tab (by tap, deep link or
  /// shortcut) asks the phone calendar sync for the phone's changes; the
  /// tabs stay mounted, so the tab itself cannot tell.
  void _followTabs(TabsRouter tabs) {
    if (identical(tabs, _tabs)) return;
    _tabs?.removeListener(_onTabChanged);
    _tabs = tabs..addListener(_onTabChanged);
    _tabIndex = tabs.activeIndex;
  }

  void _onTabChanged() {
    final int? index = _tabs?.activeIndex;
    if (index == _tabIndex) return;
    _tabIndex = index;
    if (index == _calendarTab &&
        getIt.isRegistered<PhoneCalendarSyncService>()) {
      // Rate-limited by the service.
      getIt<PhoneCalendarSyncService>().requestPull();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFirstFrame());
  }

  /// First-run onboarding, then (once) the notifications primer, then (once
  /// per updated version) the "What's new" sheet over Home.
  Future<void> _onFirstFrame() async {
    final WhatsNewGate whatsNew = getIt<WhatsNewGate>();
    // Sample before `FirstRunGate` claims the onboarding key so a fresh
    // install is never mistaken for a 1.0.x upgrade.
    final bool hadPriorInstall = await whatsNew.hasPriorInstallSignal();
    // Recorded before onboarding, which may be interrupted: the next launch
    // must not take a new install for an update.
    if (!hadPriorInstall) await whatsNew.recordFreshInstall();
    await _maybeFirstRun();
    if (!mounted) return;
    await maybeShowPushPrimer(context);
    if (!mounted) return;
    await _maybeShowWhatsNew(whatsNew, hadPriorInstall: hadPriorInstall);
  }

  /// Shows the "What's new" bottom sheet once after an update, only when Home
  /// is unobstructed (no pushed route, no modal/paywall, no deep link flow).
  Future<void> _maybeShowWhatsNew(
    WhatsNewGate gate, {
    required bool hadPriorInstall,
  }) async {
    final WhatsNewRelease? release = await gate.pendingRelease(
      hasPriorInstall: hadPriorInstall,
    );
    if (release == null || !mounted || !_canShowWhatsNew()) return;
    // Presented in the same step as the check, so no other sheet can slip in
    // between; marked seen only once it really is on screen.
    final Future<void> closed = showWhatsNewSheet(context, release: release);
    await gate.markSeen(release.version);
    await closed;
  }

  bool _canShowWhatsNew() {
    final AppRouter router = getIt<AppRouter>();
    if (router.current.name != HomeShellRoute.name) return false;
    final TabsRouter? tabs = router.innerRouterOf<TabsRouter>(
      HomeShellRoute.name,
    );
    if (tabs != null && tabs.activeIndex != 0) return false;
    if (getIt<RootNavigator>().observer.popupOnTop) return false;
    if (getIt.isRegistered<AppActionDispatcher>() &&
        getIt<AppActionDispatcher>().hasPendingAction) {
      return false;
    }
    if (getIt.isRegistered<DeepLinkService>() &&
        getIt<DeepLinkService>().hasPendingInitialLink) {
      return false;
    }
    return true;
  }

  /// Shows the first-run onboarding once per user (see [FirstRunGate]),
  /// then performs the chosen action; skipping just stays on Home.
  Future<void> _maybeFirstRun() async {
    if (!await getIt<FirstRunGate>().shouldShow()) return;
    if (!mounted) return;
    final OnboardingChoice? choice = await context.router
        .push<OnboardingChoice?>(const OnboardingRoute());
    Analytics.track(
      AnalyticsEvent.onboardingChoice,
      props: <String, Object?>{'choice': choice?.name ?? 'skipped'},
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case OnboardingChoice.shoppingList:
        final String name = AppLocalizations.of(context)
            .onboardingShoppingListName;
        final list = await getIt<CreateListUseCase>()(
          name: name,
          type: ListType.simple,
        );
        if (!mounted) return;
        unawaited(context.router.push(ListDetailRoute(listId: list.id)));
      case OnboardingChoice.expense:
        await showAddTransactionSheet(context);
      case OnboardingChoice.event:
        await showAddEventSheet(context);
    }
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabChanged);
    _quickAddOpen.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AutoTabsRouter(
      duration: context.motion(AppMotion.durationBase),
      curve: AppMotion.easeStandard,
      routes: const [
        HomeRoute(),
        ListsRoute(),
        FinanceRoute(),
        CalendarRoute(),
      ],
      builder: (BuildContext context, Widget child) {
        final TabsRouter tabsRouter = AutoTabsRouter.of(context);
        _followTabs(tabsRouter);
        return Scaffold(
          body: _ShellSyncStatusBar(child: child),
          bottomNavigationBar: ValueListenableBuilder<bool>(
            valueListenable: _quickAddOpen,
            builder: (BuildContext context, bool open, _) => AppTabBar(
              currentIndex: tabsRouter.activeIndex,
              onTap: tabsRouter.setActiveIndex,
              onFabPressed: () => _openQuickAdd(
                context,
                _quickAddOpen,
                // Respect the day picked on the Calendar tab's strip.
                calendarDay: tabsRouter.activeIndex == _calendarTab
                    ? getIt<SelectedCalendarDayStore>().day
                    : null,
              ),
              fabOpen: open,
              fabSemanticLabel: l10n.add,
              items: [
                AppTabItem(icon: Icons.home_outlined, label: l10n.tabHome),
                AppTabItem(icon: Icons.checklist_rounded, label: l10n.tabLists),
                AppTabItem(
                  icon: Icons.account_balance_wallet_outlined,
                  label: l10n.tabFinance,
                ),
                AppTabItem(
                  icon: Icons.calendar_today_outlined,
                  label: l10n.tabCalendar,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Combines `SyncEngine.status` with `SessionCubit.offline` for
/// [AppSyncStatusBar] (a floating pill over [child]). Nested `StreamBuilder`s rather than a shared
/// `combineLatest` helper: both streams already replay their current
/// value to a new subscriber (see each getter's doc comment), so there is
/// no "wait for both to have emitted once" concern a real combine-latest
/// would otherwise need to handle.
class _ShellSyncStatusBar extends StatelessWidget {
  const _ShellSyncStatusBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SyncEngine syncEngine = getIt<SyncEngine>();
    final SessionCubit session = getIt<SessionCubit>();
    return StreamBuilder<bool>(
      stream: session.offline,
      initialData: session.isOffline,
      builder: (context, offlineSnapshot) {
        return StreamBuilder<SyncStatus>(
          stream: syncEngine.status,
          initialData: syncEngine.currentStatus,
          builder: (context, statusSnapshot) {
            return AppSyncStatusBar(
              status: statusSnapshot.data ?? SyncStatus.idle,
              offline: offlineSnapshot.data ?? false,
              child: child,
            );
          },
        );
      },
    );
  }
}
