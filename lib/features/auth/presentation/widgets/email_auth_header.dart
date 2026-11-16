import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_large_title_header.dart';

/// The email sign-in large-title header (LargeTitleHeader README): back
/// link, then the title in `display`.
class EmailAuthHeader extends StatelessWidget {
  const EmailAuthHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) =>
      AppLargeTitleHeader(title: title, titleInset: 0);
}
