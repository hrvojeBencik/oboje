import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Back chevron plus centered heading, matching the header row shared by
/// `PairingGenerate.dc.html` / `PairingEnter.dc.html`.
class PairingHeader extends StatelessWidget {
  const PairingHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.tapTarget,
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.router.maybePop(),
            icon: const Icon(Icons.chevron_left, color: AppColors.textPrimary),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.heading,
            ),
          ),
          const SizedBox(width: AppSizes.tapTarget),
        ],
      ),
    );
  }
}
