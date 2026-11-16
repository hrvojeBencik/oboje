import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Row pairing a heading title with an optional trailing text action
/// (e.g. "See all"), matching the section headers in the design canvas.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: context.textStyles.heading),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: context.textStyles.label.copyWith(
                color: context.colors.accentText,
              ),
            ),
          ),
      ],
    );
  }
}
