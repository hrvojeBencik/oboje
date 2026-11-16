import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';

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

/// Numeric keypad for money entry: 3-column grid, 56px-tall keys, surface
/// fill, radius 12, Sora 22/w600 digits. Emits '0'-'9', ',' and 'backspace'.
class AppAmountNumpad extends StatelessWidget {
  const AppAmountNumpad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 56,
        mainAxisSpacing: AppSpacing.space2,
        crossAxisSpacing: AppSpacing.space2,
      ),
      itemBuilder: (BuildContext context, int index) {
        final String key = _keys[index];
        return _NumpadKey(value: key, onTap: () => onKey(key));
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
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.radiusSm),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.radiusSm),
        onTap: onTap,
        child: Center(
          child: value == 'backspace'
              ? Icon(Icons.backspace_outlined, color: context.colors.text)
              : Text(
                  value,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamily,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: context.colors.text,
                  ),
                ),
        ),
      ),
    );
  }
}
