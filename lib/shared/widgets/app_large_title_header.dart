import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

/// The top of a pushed screen (LargeTitleHeader README), expanded: a 44px
/// bar with a back link in `accent-text` (chevron plus an optional
/// [backLabel]) and [actions] on the right, then the [title] in `display`
/// and an optional [subtitle] in `caption`.
///
/// [title] may be null for screens that show their own title below (the
/// bar then holds only the back link and actions). The back link calls
/// [onBack], or pops the current route.
class AppLargeTitleHeader extends StatelessWidget {
  const AppLargeTitleHeader({
    super.key,
    this.title,
    this.subtitle,
    this.backLabel,
    this.actions = const <Widget>[],
    this.onBack,
    this.showBack = true,
    this.titleInset = AppSpacing.space4,
  });

  final String? title;
  final String? subtitle;
  final String? backLabel;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool showBack;

  /// Side inset of the title and subtitle; 0 when the screen already pads
  /// its content.
  final double titleInset;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: AppSizing.tapTarget,
          child: Row(
            children: [
              if (showBack)
                Semantics(
                  button: true,
                  label: backLabel == null
                      ? MaterialLocalizations.of(context).backButtonTooltip
                      : null,
                  child: InkWell(
                    key: const Key('appLargeTitleBack'),
                    borderRadius: BorderRadius.circular(AppRadius.radiusPill),
                    onTap: onBack ?? () => context.router.maybePop(),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: AppSizing.tapTarget,
                        minHeight: AppSizing.tapTarget,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chevron_left,
                            color: c.accentText,
                            size: AppSizing.icon + 4,
                          ),
                          if (backLabel != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpacing.space2,
                              ),
                              child: Text(
                                backLabel!,
                                style: context.textStyles.bodyLg.copyWith(
                                  color: c.accentText,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              ...actions,
            ],
          ),
        ),
        if (title != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: titleInset),
            child: Text(
              title!,
              style: context.textStyles.display,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (subtitle != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              titleInset,
              AppSpacing.space1,
              titleInset,
              0,
            ),
            child: Text(subtitle!, style: context.textStyles.caption),
          ),
      ],
    );
  }
}
