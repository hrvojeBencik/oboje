import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import 'spending_format.dart';

/// The month title with previous/next arrows. [onNext] is `null` on the
/// current month, which disables the arrow (never beyond the current
/// month). Swiping is handled by the screen around the content.
class SpendingMonthSwitcher extends StatelessWidget {
  const SpendingMonthSwitcher({
    super.key,
    required this.month,
    required this.today,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final DateTime today;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppColorTokens c = context.colors;
    return Row(
      children: [
        _Arrow(
          icon: Icons.chevron_left,
          label: l10n.overviewPrevMonth,
          color: c.text,
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            spendingMonthTitle(context, month, today),
            key: const Key('spendingMonthTitle'),
            textAlign: TextAlign.center,
            style: context.textStyles.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _Arrow(
          icon: Icons.chevron_right,
          label: l10n.overviewNextMonth,
          color: c.text,
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizing.tapTarget,
      height: AppSizing.tapTarget,
      child: IconButton(
        padding: EdgeInsets.zero,
        tooltip: label,
        icon: Icon(icon, color: color),
        disabledColor: context.colors.line,
        onPressed: onPressed,
      ),
    );
  }
}
