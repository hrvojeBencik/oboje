import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../../core/theme/theme.dart';
import '../../../../features/calendar/presentation/widgets/add_event_sheet.dart';
import '../../../../features/finance/domain/entities/transaction.dart';
import '../../../../features/finance/presentation/widgets/add_transaction_sheet.dart';
import '../../../../features/lists/presentation/widgets/quick_add_item_sheet.dart';
import '../../../../features/session/presentation/bloc/session_cubit.dart';
import '../../../../shared/widgets/app_sync_status_bar.dart';
import '../../../../shared/widgets/app_tab_bar.dart';
import '../widgets/quick_add_sheet.dart';
import '../../../../shared/widgets/app_snack_bar.dart';

/// Opens the quick-add sheet, then chains into `AddTransactionSheet` or
/// `QuickAddItemSheet` depending on which shortcut was tapped.
Future<void> _openQuickAdd(
  BuildContext context,
  ValueNotifier<bool> sheetOpen,
) async {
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
      await showAddEventSheet(context);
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

  @override
  void dispose() {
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
        return Scaffold(
          body: Column(
            children: [
              const _ShellSyncStatusBar(),
              Expanded(child: child),
            ],
          ),
          bottomNavigationBar: ValueListenableBuilder<bool>(
            valueListenable: _quickAddOpen,
            builder: (BuildContext context, bool open, _) => AppTabBar(
              currentIndex: tabsRouter.activeIndex,
              onTap: tabsRouter.setActiveIndex,
              onFabPressed: () => _openQuickAdd(context, _quickAddOpen),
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
/// [AppSyncStatusBar]. Nested `StreamBuilder`s rather than a shared
/// `combineLatest` helper: both streams already replay their current
/// value to a new subscriber (see each getter's doc comment), so there is
/// no "wait for both to have emitted once" concern a real combine-latest
/// would otherwise need to handle.
class _ShellSyncStatusBar extends StatelessWidget {
  const _ShellSyncStatusBar();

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
            );
          },
        );
      },
    );
  }
}
