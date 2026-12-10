import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_entrance.dart';

/// One page of the weekly check-in: a small section label, a headline and
/// the rows below it, each rising in with a short stagger. Scrolls when the
/// content is taller than the screen (large text sizes).
class CheckinPage extends StatelessWidget {
  const CheckinPage({
    super.key,
    required this.eyebrow,
    required this.headline,
    this.subhead,
    this.children = const <Widget>[],
  });

  final String eyebrow;
  final String headline;

  /// A quieter line under the headline.
  final String? subhead;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space6,
        AppSpacing.space6,
        AppSpacing.space6,
        AppSpacing.space6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppEntrance(
            child: Text(
              eyebrow,
              style: context.textStyles.overline.copyWith(color: c.accentText),
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          AppEntrance(
            index: 1,
            child: Text(headline, style: context.textStyles.display),
          ),
          if (subhead != null) ...[
            const SizedBox(height: AppSpacing.space2),
            AppEntrance(
              index: 2,
              child: Text(
                subhead!,
                style: context.textStyles.body.copyWith(color: c.textMuted),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.space6),
          for (int i = 0; i < children.length; i++) ...[
            AppEntrance(
              index: i + (subhead != null ? 3 : 2),
              child: children[i],
            ),
            if (i < children.length - 1)
              const SizedBox(height: AppSpacing.space3),
          ],
        ],
      ),
    );
  }
}

/// A card with a round icon, a title and an optional quieter line.
class CheckinRow extends StatelessWidget {
  const CheckinRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Tints the icon with the accent colour.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBubble(icon: icon, accent: accent),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.space2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.textStyles.heading),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      subtitle!,
                      style: context.textStyles.body.copyWith(
                        color: c.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, required this.accent});

  final IconData icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: accent ? c.accentSoft : c.surfaceAlt,
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: AppSizing.tapTarget,
        height: AppSizing.tapTarget,
        child: Icon(
          icon,
          size: AppSizing.iconSmall,
          color: accent ? c.accentText : c.textMuted,
        ),
      ),
    );
  }
}
