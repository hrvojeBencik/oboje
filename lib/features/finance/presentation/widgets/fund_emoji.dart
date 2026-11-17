import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import 'finance_icon_picker.dart';

/// The pot icons offered by the fund form: one emoji each, no dependency.
const List<String> fundEmojis = [
  '🐷',
  '💰',
  '✈️',
  '🏖️',
  '🌍',
  '🏠',
  '🛋️',
  '🚗',
  '🚲',
  '💍',
  '👶',
  '🎓',
  '💻',
  '📱',
  '🎸',
  '🎁',
  '🍽️',
  '🏕️',
  '🐶',
  '🎄',
  '❤️',
  '🛡️',
  '⭐',
  '🎉',
];

/// The icon a new fund starts with.
String get defaultFundEmoji => fundEmojis.first;

/// A fund's icon: the Material icon for a legacy icon key, otherwise the
/// stored emoji itself.
class FundGlyph extends StatelessWidget {
  const FundGlyph({super.key, required this.icon, this.size = 24});

  final String icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (financeIconKeys.contains(icon)) {
      return Icon(financeIconFor(icon), size: size, color: context.colors.text);
    }
    return Text(
      icon,
      style: TextStyle(fontSize: size * 0.9, height: 1),
      textScaler: TextScaler.noScaling,
    );
  }
}

/// A grid of [fundEmojis]; the selected one sits on an accent disc.
class FundEmojiPicker extends StatelessWidget {
  const FundEmojiPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.space2,
      runSpacing: AppSpacing.space2,
      children: [
        for (final String emoji in fundEmojis)
          Semantics(
            button: true,
            selected: emoji == selected,
            label: '${l10n.fundIconTitle} $emoji',
            child: GestureDetector(
              key: Key('fundEmoji-$emoji'),
              onTap: () => onChanged(emoji),
              child: Container(
                width: AppSizing.tapTarget,
                height: AppSizing.tapTarget,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: emoji == selected
                      ? context.colors.accent
                      : context.colors.surfaceAlt,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 22, height: 1),
                  textScaler: TextScaler.noScaling,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
