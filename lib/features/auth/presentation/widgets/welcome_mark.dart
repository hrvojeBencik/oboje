import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import 'oboje_logo_mark.dart';

/// The Oboje mark as the welcome screen's one picture: wider than the
/// screen, running off its right edge. It takes whatever height the text
/// and buttons leave, and shrinks on small phones instead of pushing them
/// down.
class WelcomeMark extends StatelessWidget {
  const WelcomeMark({super.key});

  static const double _minHeight = 140;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width * 1.12;
    return SizedBox(
      height: _minHeight,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        maxWidth: width,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.space6),
          child: FittedBox(
            alignment: Alignment.centerLeft,
            child: ObojeLogoMark(width: width),
          ),
        ),
      ),
    );
  }
}
