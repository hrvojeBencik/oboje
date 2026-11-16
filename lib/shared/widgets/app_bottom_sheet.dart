import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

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
      backgroundColor: context.colors.surface,
      // Without this the sheet is capped at 9/16 of the screen height, so
      // taller content (or a shorter screen with the keyboard open) simply
      // overflows instead of scrolling.
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.radiusXl),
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
                        color: context.colors.line,
                        borderRadius: BorderRadius.circular(
                          AppRadius.radiusPill,
                        ),
                      ),
                    ),
                  ),
                  if (title != null) ...[
                    const SizedBox(height: AppSpacing.space4),
                    Text(title, style: context.textStyles.heading),
                  ],
                  const SizedBox(height: AppSpacing.space3),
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
