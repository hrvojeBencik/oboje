import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/plus/plus_access.dart';
import '../../../../core/plus/plus_status.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_badge.dart';

/// The small "Plus" badge on a gated entry point. It shows only while the
/// partnership does not have Plus, and disappears the moment it does.
class PlusBadge extends StatelessWidget {
  const PlusBadge({super.key, this.access}) : _mark = false;

  /// A small round mark for the corner of an icon button, where the word
  /// would cover the icon.
  const PlusBadge.mark({super.key, this.access}) : _mark = true;

  final bool _mark;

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
        if (_mark) {
          return Semantics(
            label: AppLocalizations.of(context).plusBadge,
            child: Container(
              key: const Key('plusBadge'),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: context.colors.accent,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_rounded,
                size: 12,
                color: context.colors.onAccent,
              ),
            ),
          );
        }
        return AppBadge(
          key: const Key('plusBadge'),
          label: AppLocalizations.of(context).plusBadge,
          tone: AppBadgeTone.linked,
        );
      },
    );
  }
}
