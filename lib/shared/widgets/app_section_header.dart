import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/util/locale_case.dart';

/// SectionHeader README variants.
enum AppSectionHeaderStyle {
  /// An `overline` label (upper-cased) in `text-muted`: the default above
  /// a group of rows or cards.
  overline,

  /// A `heading` label, with an optional [AppSectionHeader.count] in
  /// `caption`: sections on Home.
  heading,
}

/// The label above a group of rows or cards (SectionHeader README), with
/// an optional action in `accent-text` on the right ("See all"), which
/// keeps a 44px touch area. Callers leave `space-6` above and `space-2`
/// below.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.style = AppSectionHeaderStyle.overline,
    this.count,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final AppSectionHeaderStyle style;

  /// Heading style only: a short count shown on the right ("4 open") when
  /// there is no action.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final bool overline = style == AppSectionHeaderStyle.overline;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              overline ? upperCase(title) : title,
              style: overline
                  ? context.textStyles.overline
                  : context.textStyles.heading,
            ),
          ),
        ),
        if (actionLabel != null)
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizing.tapTarget,
                  minWidth: AppSizing.tapTarget,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    actionLabel!,
                    style: context.textStyles.label.copyWith(
                      color: context.colors.accentText,
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (count != null)
          Text(count!, style: context.textStyles.caption),
      ],
    );
  }
}
