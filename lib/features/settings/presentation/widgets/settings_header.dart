import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

/// Back chevron plus centered heading, matching the header row in
/// `Settings.dc.html`.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizing.tapTarget,
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.router.maybePop(),
            icon: Icon(Icons.chevron_left, color: context.colors.text),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: context.textStyles.heading,
            ),
          ),
          const SizedBox(width: AppSizing.tapTarget),
        ],
      ),
    );
  }
}
