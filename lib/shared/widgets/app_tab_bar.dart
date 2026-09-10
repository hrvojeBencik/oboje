import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

part 'app_tab_bar_parts.dart';

/// One entry of [AppTabBar]: an icon plus its label.
class AppTabItem {
  const AppTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Bottom tab bar matching `.tabbar`: 84px, surface, 1px top border, four
/// tabs around a centered 56px accent FAB raised 34px.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onFabPressed,
    required this.items,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onFabPressed;
  final List<AppTabItem> items;

  @override
  Widget build(BuildContext context) {
    final int fabIndex = items.length ~/ 2;
    // The FAB is raised 34px above the bar, so it needs its own hit-testable
    // space above the bar's own box: unlike the web mockup (which lets the
    // negative-margin FAB overflow into paint-only space), Flutter hit-tests
    // by layout bounds, so a plain overflow would render correctly but be
    // untappable. A Stack taller than the bar keeps the FAB tappable.
    return SizedBox(
      height: AppSizes.tabBarHeight + _fabProtrusion,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            height: AppSizes.tabBarHeight,
            padding: const EdgeInsets.only(top: AppSizes.s8),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i == fabIndex) const SizedBox(width: AppSizes.fabSize),
                  _TabButton(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ],
              ],
            ),
          ),
          Positioned(top: 0, child: _FabButton(onPressed: onFabPressed)),
        ],
      ),
    );
  }
}

const double _fabProtrusion = 34;
