import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';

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
        ? AppColors.financeSoft
        : AppColors.accentSoft;
    final Color foreground = isSimple
        ? AppColors.finance
        : AppColors.accentText;

    return Container(
      height: _badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s8 + 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Text(
        isSimple ? l10n.listTypeSimple : l10n.listTypeComplex,
        style: AppTextStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
