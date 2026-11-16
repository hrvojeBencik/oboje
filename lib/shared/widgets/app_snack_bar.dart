import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// Content of a snackbar (Snackbar README). The snackbar itself is the
/// theme's inverted surface (`text` fill, `bg` text, `radius-md`,
/// floating); this adds the two spec variants:
///
/// * **Undo** ([drain] set): a thin 3px `accent` bar under the message
///   that drains over [drain], showing the time left to undo.
/// * **Confirmation** ([confirm] true): a `positive` tick before the
///   message.
class AppSnackBarContent extends StatelessWidget {
  const AppSnackBarContent({
    super.key,
    required this.message,
    this.drain,
    this.confirm = false,
  });

  final String message;
  final Duration? drain;
  final bool confirm;

  @override
  Widget build(BuildContext context) {
    // The snackbar is inverted, so colours come from the other theme:
    // its `positive` and `accent` read on this theme's `text` fill.
    final AppColorTokens inverse = AppColorTokens.of(
      Theme.of(context).brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    );
    final Widget text = Text(message);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (confirm)
          Row(
            children: [
              Icon(
                Icons.check,
                key: const Key('appSnackBarTick'),
                size: AppSizing.iconSmall,
                color: inverse.positive,
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(child: text),
            ],
          )
        else
          text,
        if (drain != null) ...[
          const SizedBox(height: AppSpacing.space2),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 1, end: 0),
              duration: drain!,
              builder: (BuildContext context, double left, _) => Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  key: const Key('appSnackBarDrain'),
                  widthFactor: left,
                  child: Container(height: 3, color: inverse.accent),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
