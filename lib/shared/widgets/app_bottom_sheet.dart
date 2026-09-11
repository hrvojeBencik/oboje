import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

/// Modal bottom sheet matching `.sheet`: surface, top radius 24, 40x4
/// border-colored grabber, padding 12/20/40/20, heading title.
abstract class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.surface,
      // Without this the sheet is capped at 9/16 of the screen height, so
      // taller content (or a shorter screen with the keyboard open) simply
      // overflows instead of scrolling.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXl),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusFull,
                        ),
                      ),
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: AppSizes.s16),
                    Text(title, style: AppTextStyles.heading),
                  ],
                  const SizedBox(height: AppSizes.s12),
                  child,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
