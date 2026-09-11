import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Animation duration for the checked/unchecked transition, shared with
/// `AppCheckRow`'s checkbox `AnimatedContainer` so both animate in
/// lockstep.
const Duration appCheckRowAnimationDuration = Duration(milliseconds: 200);

/// The animated text part of `AppCheckRow`, matching `.strike`: fades to
/// `AppColors.textMuted` and gains a line-through decoration once
/// [checked]. Split out of `app_check_row.dart` to keep that file within
/// its line budget.
class AppCheckRowText extends StatelessWidget {
  const AppCheckRowText({super.key, required this.text, required this.checked});

  final String text;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      duration: appCheckRowAnimationDuration,
      style: AppTextStyles.body.copyWith(
        color: checked ? AppColors.textMuted : AppColors.textPrimary,
        decoration: checked ? TextDecoration.lineThrough : TextDecoration.none,
      ),
      child: Text(text),
    );
  }
}
