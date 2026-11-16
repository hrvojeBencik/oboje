import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_large_title_header.dart';

/// The pairing screen's large-title header (LargeTitleHeader README) with
/// a state-dependent back link or settings action.
///
/// When [onBack] is provided (the "waiting" and "entering" states) the
/// back link calls it and there is no action. When [onBack] is `null` (the "choose" state, and the
/// transient "generating"/"failure" states, which already offer their own
/// way back inline) there is no back link and the action is a settings
/// shortcut into [SettingsRoute] — otherwise an unpaired user has
/// no way to reach Settings and sign out.
class PairingHeader extends StatelessWidget {
  const PairingHeader({super.key, required this.title, this.onBack});

  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return AppLargeTitleHeader(
      title: title,
      showBack: onBack != null,
      onBack: onBack,
      actions: [
        if (onBack == null)
          SizedBox(
            width: AppSizing.tapTarget,
            height: AppSizing.tapTarget,
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () => context.router.push(const SettingsRoute()),
              icon: Icon(Icons.settings_outlined, color: context.colors.text),
            ),
          ),
      ],
    );
  }
}
