import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_skeleton.dart';

/// Loading skeleton for the receipt archive grid.
class ReceiptsSkeletonSliver extends StatelessWidget {
  const ReceiptsSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(AppSpacing.space4),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: AppSpacing.space2,
          mainAxisSpacing: AppSpacing.space3,
          childAspectRatio: 0.72,
        ),
        itemCount: 6,
        itemBuilder: (_, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: AppSkeleton(height: double.infinity)),
            SizedBox(height: AppSpacing.space1),
            AppSkeleton(width: 56, height: 14),
            SizedBox(height: AppSpacing.space1),
            AppSkeleton(width: 40, height: 10),
          ],
        ),
      ),
    );
  }
}
