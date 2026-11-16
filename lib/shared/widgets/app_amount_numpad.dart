import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/theme.dart';
import 'app_pressable.dart';

const List<String> _keys = <String>[
  '1',
  '2',
  '3',
  '4',
  '5',
  '6',
  '7',
  '8',
  '9',
  ',',
  '0',
  'backspace',
];

/// The amount keypad (AmountNumpad README): a 3-column grid of 56px
/// `surface` keys with `radius-sm` and `space-2` gaps, digits in the
/// `numpad` style. Emits '0'-'9', ',' and 'backspace'.
///
/// Each key dips to 0.93 on the spring (`ease-spring`, `duration-fast`),
/// darkens to `surface-alt` while held, and gives a light haptic.
class AppAmountNumpad extends StatelessWidget {
  const AppAmountNumpad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  /// Not a token: key height from the AmountNumpad README.
  static const double keyHeight = 56;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: keyHeight,
        mainAxisSpacing: AppSpacing.space2,
        crossAxisSpacing: AppSpacing.space2,
      ),
      itemBuilder: (BuildContext context, int index) {
        final String key = _keys[index];
        return _NumpadKey(
          value: key,
          onTap: () {
            HapticFeedback.lightImpact();
            onKey(key);
          },
        );
      },
    );
  }
}

class _NumpadKey extends StatelessWidget {
  const _NumpadKey({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final bool isBackspace = value == 'backspace';
    return Semantics(
      button: true,
      label: isBackspace
          ? MaterialLocalizations.of(context).deleteButtonTooltip
          : null,
      child: AppPressable(
        onTap: onTap,
        pressedScale: 0.93,
        curve: AppMotion.easeSpring,
        builder: (BuildContext context, AppPressState state) =>
            AnimatedContainer(
              duration: context.motion(AppMotion.durationFast),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: state.pressed ? c.surfaceAlt : c.surface,
                borderRadius: BorderRadius.circular(AppRadius.radiusSm),
              ),
              child: isBackspace
                  ? Icon(Icons.backspace_outlined, color: c.text)
                  : Text(
                      value,
                      style: context.textStyles.numpad.copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
            ),
      ),
    );
  }
}
