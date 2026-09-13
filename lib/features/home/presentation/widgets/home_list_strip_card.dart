import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../lists/domain/entities/shopping_list.dart';

/// Two-letter monogram from [name], mirroring `ListCard`'s private
/// `_monogram` (../../../lists/presentation/widgets/list_card.dart) —
/// duplicated rather than shared since that widget's row layout doesn't
/// fit this compact horizontal card.
String _monogram(String name) {
  final List<String> words = name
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

String _subtitle(AppLocalizations l10n, ShoppingList list) {
  if (list.type == ListType.simple) return l10n.itemsLeft(list.openCount);
  final int done = list.totalCount - list.openCount;
  return l10n.itemsDone(done, list.totalCount);
}

/// One compact card in `HomeListsStrip`: monogram, name and item-count
/// subtitle. Tapping opens the list's detail screen.
class HomeListStripCard extends StatelessWidget {
  const HomeListStripCard({super.key, required this.list});

  final ShoppingList list;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SizedBox(
      width: 150,
      child: AppCard(
        padding: const EdgeInsets.all(AppSizes.s12),
        onTap: () => context.router.push(ListDetailRoute(listId: list.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSizes.s8,
          children: [
            Container(
              width: AppSizes.s48 - 8,
              height: AppSizes.s48 - 8,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
              child: Text(
                _monogram(list.name),
                style: AppTextStyles.amount(14),
              ),
            ),
            Text(
              list.name,
              style: AppTextStyles.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(_subtitle(l10n, list), style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
