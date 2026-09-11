import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';

/// A caption label over an [AppCard] of divided rows, matching the
/// PROFILE / PARTNER / PARTNERSHIP / ACCOUNT groups in `Settings.dc.html`.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.caption, required this.rows});

  final String caption;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(caption, style: AppTextStyles.caption),
        const SizedBox(height: AppSizes.s8),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// One tappable/plain row inside a [SettingsGroup], matching the `.row`
/// pattern in `Settings.dc.html`: leading content, optional trailing
/// chevron.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.child,
    this.onTap,
    this.showChevron = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s16,
          vertical: AppSizes.s12 + AppSizes.s4,
        ),
        child: Row(
          children: [
            Expanded(child: child),
            if (showChevron)
              const Icon(
                Icons.chevron_right,
                size: AppSizes.iconSm,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
