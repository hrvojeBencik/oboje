import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/sync/sync_engine.dart';
import '../../../../core/sync/sync_status.dart';
import '../../../../features/calendar/presentation/widgets/add_event_sheet.dart';
import '../../../../features/finance/domain/entities/transaction.dart';
import '../../../../features/finance/presentation/widgets/add_transaction_sheet.dart';
import '../../../../features/lists/presentation/widgets/quick_add_item_sheet.dart';
import '../../../../shared/widgets/app_sync_status_bar.dart';
import '../../../../shared/widgets/app_tab_bar.dart';
import '../widgets/quick_add_sheet.dart';

/// Opens the quick-add sheet, then chains into `AddTransactionSheet` or
/// `QuickAddItemSheet` depending on which shortcut was tapped.
Future<void> _openQuickAdd(BuildContext context) async {
  final QuickAddAction? action = await showQuickAddSheet(context);
  if (!context.mounted) return;
  switch (action) {
    case QuickAddAction.expense:
      final Transaction? transaction = await showAddTransactionSheet(context);
      if (transaction != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).transactionSaved),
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

/// Tab shell hosting Home, Lists, Finance and Calendar behind [AppTabBar],
/// whose centered FAB opens the quick-add sheet.
@RoutePage()
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AutoTabsRouter(
      routes: const [
        HomeRoute(),
        ListsRoute(),
        FinanceRoute(),
        CalendarRoute(),
      ],
      builder: (BuildContext context, Widget child) {
        final TabsRouter tabsRouter = AutoTabsRouter.of(context);
        final SyncEngine syncEngine = getIt<SyncEngine>();
        return Scaffold(
          body: Column(
            children: [
              StreamBuilder<SyncStatus>(
                stream: syncEngine.status,
                initialData: syncEngine.currentStatus,
                builder: (context, snapshot) {
                  return AppSyncStatusBar(
                    status: snapshot.data ?? SyncStatus.idle,
                  );
                },
              ),
              Expanded(child: child),
            ],
          ),
          bottomNavigationBar: AppTabBar(
            currentIndex: tabsRouter.activeIndex,
            onTap: tabsRouter.setActiveIndex,
            onFabPressed: () => _openQuickAdd(context),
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
        );
      },
    );
  }
}
