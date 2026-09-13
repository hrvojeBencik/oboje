import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/theme/app_text_styles.dart';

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
        mainAxisSpacing: AppSizes.s8,
        crossAxisSpacing: AppSizes.s8,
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
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        onTap: onTap,
        child: Center(
          child: value == 'backspace'
              ? const Icon(
                  Icons.backspace_outlined,
                  color: AppColors.textPrimary,
                )
              : Text(
                  value,
                  style: const TextStyle(
                    fontFamily: AppFonts.heading,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
