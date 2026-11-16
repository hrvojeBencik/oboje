import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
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
        Text(caption, style: context.textStyles.caption),
        const SizedBox(height: AppSpacing.space2),
        AppCard(
          child: Column(
            children: [
              for (int i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, color: context.colors.line),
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
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3 + AppSpacing.space1,
        ),
        child: Row(
          children: [
            Expanded(child: child),
            if (showChevron)
              Icon(
                Icons.chevron_right,
                size: AppSizing.iconSmall,
                color: context.colors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
