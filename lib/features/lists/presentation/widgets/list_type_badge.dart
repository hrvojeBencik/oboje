import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';

const double _badgeHeight = 24;

/// Small pill labelling a list's [ListType], matching `.badge-finance` /
/// `.badge-accent` in the design canvas.
class ListTypeBadge extends StatelessWidget {
  const ListTypeBadge({super.key, required this.type});

  final ListType type;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isSimple = type == ListType.simple;
    final Color background = isSimple
        ? context.colors.surfaceAlt
        : context.colors.accentSoft;
    final Color foreground = isSimple
        ? context.colors.textMuted
        : context.colors.accentText;

    return Container(
      height: _badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space2 + 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.radiusPill),
      ),
      child: Text(
        isSimple ? l10n.listTypeSimple : l10n.listTypeComplex,
        style: context.textStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
