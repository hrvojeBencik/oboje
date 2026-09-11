import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Header row shared by `PairingGenerate.dc.html` / `PairingEnter.dc.html`:
/// a centered heading with a state-dependent trailing/leading slot.
///
/// When [onBack] is provided (the "waiting" and "entering" states) the
/// leading slot is a working back chevron that calls it, and the trailing
/// slot is empty. When [onBack] is `null` (the "choose" state, and the
/// transient "generating"/"failure" states, which already offer their own
/// way back inline) the leading slot is empty and the trailing slot is a
/// settings shortcut into [SettingsRoute] — otherwise an unpaired user has
/// no way to reach Settings and sign out.
class PairingHeader extends StatelessWidget {
  const PairingHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.tapTarget,
      child: Row(
        children: [
          SizedBox(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            child: onBack == null
                ? null
                : IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onBack,
                    icon: const Icon(
                      Icons.chevron_left,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.heading,
            ),
          ),
          SizedBox(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            child: onBack != null
                ? null
                : IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => context.router.push(const SettingsRoute()),
                    icon: const Icon(
                      Icons.settings_outlined,
                      color: AppColors.textPrimary,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
