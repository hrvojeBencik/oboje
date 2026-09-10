import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';

/// Linear progress track matching `.progress`: 8px, surfaceAlt track,
/// finance fill, full radius, value clamped to 0..1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      child: SizedBox(
        height: AppSizes.s8,
        child: ColoredBox(
          color: AppColors.surfaceAlt,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: clamped,
            child: const ColoredBox(color: AppColors.finance),
          ),
        ),
      ),
    );
  }
}
