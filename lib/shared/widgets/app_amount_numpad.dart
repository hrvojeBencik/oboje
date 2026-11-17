import 'package:flutter/material.dart';

import '../../core/haptics/app_haptics.dart';
import '../../core/l10n/app_localizations.dart';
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
///
/// [showDecimal] false leaves the decimal key's slot empty (currencies
/// without minor units). Holding backspace emits `'clear'`. A shorter
/// [keyHeight] fits the pad on small screens.
class AppAmountNumpad extends StatelessWidget {
  const AppAmountNumpad({
    super.key,
    required this.onKey,
    this.showDecimal = true,
    this.keyHeight = defaultKeyHeight,
  });

  final ValueChanged<String> onKey;
  final bool showDecimal;
  final double keyHeight;

  /// Not a token: key height from the AmountNumpad README.
  static const double defaultKeyHeight = 56;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _keys.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: keyHeight,
        mainAxisSpacing: AppSpacing.space2,
        crossAxisSpacing: AppSpacing.space2,
      ),
      itemBuilder: (BuildContext context, int index) {
        final String key = _keys[index];
        if (key == ',' && !showDecimal) return const SizedBox.shrink();
        return _NumpadKey(
          value: key,
          onTap: () {
            AppHaptics.selection();
            onKey(key);
          },
          onLongPress: key == 'backspace'
              ? () {
                  AppHaptics.selection();
                  onKey('clear');
                }
              : null,
        );
      },
    );
  }
}

class _NumpadKey extends StatelessWidget {
  const _NumpadKey({
    required this.value,
    required this.onTap,
    this.onLongPress,
  });

  final String value;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final AppColorTokens c = context.colors;
    final bool isBackspace = value == 'backspace';
    return Semantics(
      button: true,
      label: isBackspace
          ? MaterialLocalizations.of(context).deleteButtonTooltip
          : value == ','
          ? AppLocalizations.of(context).numpadDecimal
          : value,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: onLongPress,
      child: AppPressable(
        onTap: onTap,
        onLongPress: onLongPress,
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
