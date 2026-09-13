import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';

/// Icon keys selectable for a fund or category (spec: "icon text — emoji
/// or icon key"). `FundFormSheet` picks from this fixed, emoji-free set
/// rather than a free-form emoji picker; categories management (Task 4)
/// reuses the same list.
const List<String> financeIconKeys = [
  'piggy-bank',
  'plane',
  'home',
  'car',
  'gift',
  'heart',
  'umbrella',
  'star',
];

/// The [Icon] shown for [key], falling back to the piggy bank for an
/// unrecognized key (e.g. an emoji stored before this picker existed).
IconData financeIconFor(String key) => switch (key) {
  'plane' => Icons.flight_outlined,
  'home' => Icons.home_outlined,
  'car' => Icons.directions_car_outlined,
  'gift' => Icons.card_giftcard_outlined,
  'heart' => Icons.favorite_border,
  'umbrella' => Icons.beach_access_outlined,
  'star' => Icons.star_border,
  _ => Icons.savings_outlined,
};

/// A row of selectable [financeIconKeys] circles, matching the icon
/// picker treatment in `NewList.dc.html`'s type cards (selected = filled
/// dark, unselected = `surfaceAlt`).
class FinanceIconPicker extends StatelessWidget {
  const FinanceIconPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.s8,
      runSpacing: AppSizes.s8,
      children: [
        for (final String key in financeIconKeys)
          _IconOption(
            iconKey: key,
            selected: key == selected,
            onTap: () => onChanged(key),
          ),
      ],
    );
  }
}

class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.iconKey,
    required this.selected,
    required this.onTap,
  });

  final String iconKey;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSizes.tapTarget,
        height: AppSizes.tapTarget,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.textPrimary : AppColors.surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: Icon(
          financeIconFor(iconKey),
          size: AppSizes.iconSm,
          color: selected ? AppColors.onAccent : AppColors.textPrimary,
        ),
      ),
    );
  }
}
