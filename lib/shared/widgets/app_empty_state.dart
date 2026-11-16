import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import 'app_button.dart';

/// Centered "nothing here" placeholder: 48px muted icon, heading, caption
/// body and an optional 200px-wide action button.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionVariant = AppButtonVariant.primary,
  });

  final Widget icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppButtonVariant actionVariant;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconTheme(
              data: IconThemeData(size: 48, color: context.colors.textMuted),
              child: icon,
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              title,
              style: context.textStyles.heading,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              body,
              style: context.textStyles.caption,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpacing.space4),
              SizedBox(
                width: 200,
                child: AppButton(
                  label: actionLabel!,
                  onPressed: onAction,
                  variant: actionVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
