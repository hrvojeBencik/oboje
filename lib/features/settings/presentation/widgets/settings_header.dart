import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_large_title_header.dart';

/// The Settings screen's large-title header (LargeTitleHeader README):
/// back link, then the title in `display`.
class SettingsHeader extends StatelessWidget {
  const SettingsHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => AppLargeTitleHeader(title: title);
}
