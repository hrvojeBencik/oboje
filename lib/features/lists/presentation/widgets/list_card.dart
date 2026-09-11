import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../domain/entities/shopping_list.dart';
import 'list_type_badge.dart';

/// Row for one [ShoppingList], matching `Lists.dc.html`: an optional
/// leading [dragHandle], a two-letter monogram, name + subtitle, and a
/// trailing [ListTypeBadge].
class ListCard extends StatelessWidget {
  const ListCard({
    super.key,
    required this.list,
    required this.currency,
    this.dragHandle,
    this.onTap,
  });

  final ShoppingList list;
  final String currency;
  final Widget? dragHandle;
  final VoidCallback? onTap;

  String get _monogram {
    final List<String> words = list.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      final String w = words.first;
      return (w.length >= 2 ? w.substring(0, 2) : w).toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  String _subtitle(AppLocalizations l10n) {
    if (list.type == ListType.simple) {
      return l10n.itemsLeft(list.openCount);
    }
    final int done = list.totalCount - list.openCount;
    final String base = l10n.itemsDone(done, list.totalCount);
    final int estimated = list.estimatedTotal ?? 0;
    if (estimated <= 0) return base;
    final String amount = formatMoney(estimated, currency: currency);
    return '$base · ${l10n.estimatedSuffix(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.s16),
      child: Row(
        children: [
          if (dragHandle != null) ...[
            dragHandle!,
            const SizedBox(width: AppSizes.s12 + 2),
          ],
          Container(
            width: AppSizes.avatarMd,
            height: AppSizes.avatarMd,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            ),
            child: Text(_monogram, style: AppTextStyles.amount(14)),
          ),
          const SizedBox(width: AppSizes.s12 + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(list.name, style: AppTextStyles.label),
                Text(_subtitle(l10n), style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.s12),
          ListTypeBadge(type: list.type),
        ],
      ),
    );
  }
}
