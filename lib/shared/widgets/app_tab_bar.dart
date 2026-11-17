import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/theme/theme.dart';
import 'app_pressable.dart';

part 'app_tab_bar_parts.dart';

/// One entry of [AppTabBar]: an icon plus its label.
class AppTabItem {
  const AppTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The four sections and the plus button (TabBar README), drawn in
/// Flutter as the spec's fallback for the iOS system tab bar: a 64px
/// `surface` pill with a hairline `line` border holding the tabs (icon
/// over a 10px weight-600 label; the active tab in `accent-text`, the
/// rest `text-muted`), and to its right a separate 56px `accent` plus
/// button with `shadow-float`.
///
/// The plus rotates 45 degrees into a close mark while [fabOpen] (its
/// sheet is showing), on the spring in `duration-base`.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onFabPressed,
    required this.items,
    this.fabOpen = false,
    this.fabSemanticLabel,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onFabPressed;
  final List<AppTabItem> items;
  final bool fabOpen;
  final String? fabSemanticLabel;

  /// Not a token: the height of the pill bar in the TabBar preview.
  static const double barHeight = 64;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Container(
                key: const Key('appTabBarPill'),
                height: barHeight,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                  border: Border.all(color: c.line, width: AppSizing.hairline),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (int i = 0; i < items.length; i++)
                      _TabButton(
                        item: items[i],
                        selected: i == currentIndex,
                        onTap: () {
                          if (i != currentIndex) AppHaptics.selection();
                          onTap(i);
                        },
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space2),
            _FabButton(
              onPressed: onFabPressed,
              open: fabOpen,
              semanticLabel: fabSemanticLabel,
            ),
          ],
        ),
      ),
    );
  }
}
