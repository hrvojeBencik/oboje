import 'package:flutter/material.dart';

import '../../../../core/haptics/app_haptics.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_pressable.dart';

/// One selectable plan on the paywall: name, optional savings badge and
/// the price line. The selected card gets an accent outline.
class PlusPlanCard extends StatelessWidget {
  const PlusPlanCard({
    super.key,
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String title;
  final String price;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        pressedScale: 0.98,
        builder: (BuildContext context, AppPressState state) =>
            AnimatedContainer(
              duration: context.motion(AppMotion.durationFast),
              curve: AppMotion.easeStandard,
              padding: const EdgeInsets.all(AppSpacing.space4),
              decoration: BoxDecoration(
                color: selected ? c.accentSoft : c.surface,
                borderRadius: BorderRadius.circular(AppRadius.radiusMd),
                border: Border.all(
                  color: selected ? c.accent : c.line,
                  width: selected ? 2 : AppSizing.hairline,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.space1,
                children: <Widget>[
                  Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: AppSizing.iconSmall,
                        color: selected ? c.accentText : c.textMuted,
                      ),
                      if (badge != null)
                        AppBadge(label: badge!, tone: AppBadgeTone.success),
                    ],
                  ),
                  Text(title, style: context.textStyles.label),
                  Text(price, style: context.textStyles.caption),
                ],
              ),
            ),
      ),
    );
  }
}
