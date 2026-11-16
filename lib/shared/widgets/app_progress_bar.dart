import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Linear progress track matching `.progress`: 8px, surfaceAlt track,
/// finance fill, full radius, value clamped to 0..1.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final double clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      child: SizedBox(
        height: AppSpacing.space2,
        child: ColoredBox(
          color: context.colors.surfaceAlt,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: clamped,
            child: ColoredBox(color: context.colors.accent),
          ),
        ),
      ),
    );
  }
}
