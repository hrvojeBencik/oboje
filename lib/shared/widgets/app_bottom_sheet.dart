import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Shows a modal sheet with the BottomSheet README chrome: `surface`
/// fill, `radius-xl` top corners, `shadow-sheet`, the `scrim` behind it.
/// It rises on the spring in `duration-slow`, follows the finger and
/// dismisses with velocity (drag, scrim tap or system back); with Reduce
/// Motion it simply appears in `duration-fast`.
///
/// [builder] provides the content, including its grabber and padding;
/// most callers want [AppBottomSheet.show], which adds them.
Future<T?> showAppModalSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useSafeArea = false,
}) {
  final bool reduce = AppMotion.reduceMotion(context);
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    isScrollControlled: true,
    useSafeArea: useSafeArea,
    barrierColor: context.colors.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: reduce ? AppMotion.durationFast : AppMotion.durationSlow,
      curve: reduce ? AppMotion.easeStandard : AppMotion.easeSpring,
      reverseDuration: reduce ? AppMotion.durationFast : AppMotion.durationBase,
      reverseCurve: AppMotion.easeExit,
    ),
    builder: (BuildContext sheetContext) =>
        AppSheetSurface(child: builder(sheetContext)),
  );
}

/// The sheet's own surface: `surface`, `radius-xl` top corners and
/// `shadow-sheet`.
class AppSheetSurface extends StatelessWidget {
  const AppSheetSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('appSheetSurface'),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.radiusXl),
        ),
        boxShadow: context.colors.shadowSheet,
      ),
      child: child,
    );
  }
}

/// The 36 by 5 grabber in `line` at the top of every sheet.
class AppSheetGrabber extends StatelessWidget {
  const AppSheetGrabber({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        key: const Key('appSheetGrabber'),
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: context.colors.line,
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}

/// Modal bottom sheet (BottomSheet README): grabber, an optional [title]
/// in `title`, then [child], with `space-6` side and bottom padding. The
/// height fits the content up to 90% of the screen, then the content
/// scrolls.
abstract class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
  }) {
    return showAppModalSheet<T>(
      context,
      builder: (BuildContext sheetContext) {
        final double maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.9;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space6,
                AppSpacing.space3,
                AppSpacing.space6,
                AppSpacing.space6,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppSheetGrabber(),
                  if (title != null) ...[
                    const SizedBox(height: AppSpacing.space3),
                    Text(title, style: sheetContext.textStyles.title),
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
