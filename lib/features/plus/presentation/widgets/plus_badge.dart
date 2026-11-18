import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_status.dart';
import '../../../../shared/widgets/app_badge.dart';

/// The small "Plus" badge on a gated entry point. It shows only while the
/// partnership does not have Plus, and disappears the moment it does.
class PlusBadge extends StatelessWidget {
  const PlusBadge({super.key, this.access});

  /// Defaults to the registered `PlusAccess`; shows nothing when none is
  /// registered (widget tests that do not set up DI).
  final PlusAccess? access;

  @override
  Widget build(BuildContext context) {
    final PlusAccess? plus =
        access ??
        (getIt.isRegistered<PlusAccess>() ? getIt<PlusAccess>() : null);
    if (plus == null) return const SizedBox.shrink();
    return ValueListenableBuilder<PlusStatus>(
      valueListenable: plus.listenable,
      builder: (BuildContext context, PlusStatus status, Widget? _) {
        if (plus.isPlus) return const SizedBox.shrink();
        return AppBadge(
          key: const Key('plusBadge'),
          label: AppLocalizations.of(context).plusBadge,
          tone: AppBadgeTone.linked,
        );
      },
    );
  }
}
