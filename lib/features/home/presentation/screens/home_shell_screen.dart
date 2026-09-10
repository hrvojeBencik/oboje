import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../widgets/quick_add_sheet.dart';

/// Tab shell hosting Home, Lists, Finance and Calendar. `AutoTabsScaffold`
/// is not used because its bottom bar cannot host the FAB layout; this is a
/// plain `Row` of tab buttons until Task 5 supplies `AppTabBar`.
@RoutePage()
class HomeShellScreen extends StatelessWidget {
  const HomeShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: const [
        HomeRoute(),
        ListsRoute(),
        FinanceRoute(),
        CalendarRoute(),
      ],
      builder: (BuildContext context, Widget child) {
        final TabsRouter tabsRouter = AutoTabsRouter.of(context);
        final AppLocalizations l10n = AppLocalizations.of(context);
        return Scaffold(
          body: child,
          floatingActionButton: FloatingActionButton(
            onPressed: () => showQuickAddSheet(context),
            child: const Icon(Icons.add),
          ),
          bottomNavigationBar: SafeArea(
            child: SizedBox(
              height: AppSizes.tabBarHeight,
              child: Row(
                children: [
                  _TabButton(
                    label: l10n.tabHome,
                    selected: tabsRouter.activeIndex == 0,
                    onTap: () => tabsRouter.setActiveIndex(0),
                  ),
                  _TabButton(
                    label: l10n.tabLists,
                    selected: tabsRouter.activeIndex == 1,
                    onTap: () => tabsRouter.setActiveIndex(1),
                  ),
                  _TabButton(
                    label: l10n.tabFinance,
                    selected: tabsRouter.activeIndex == 2,
                    onTap: () => tabsRouter.setActiveIndex(2),
                  ),
                  _TabButton(
                    label: l10n.tabCalendar,
                    selected: tabsRouter.activeIndex == 3,
                    onTap: () => tabsRouter.setActiveIndex(3),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: TextButton(
        onPressed: onTap,
        child: Text(
          label,
          style: AppTextStyles.label.copyWith(
            color: selected ? AppColors.accent : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
