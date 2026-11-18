import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_budget_bar.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../domain/entities/shopping_list.dart';
import '../../../../core/util/locale_case.dart';

/// One list on the Lists screen (ListCard README): an optional leading
/// [dragHandle], a 40px `accent-soft` tile with the list's monogram, the
/// name in `heading` and one `caption` line with the counts. There is no
/// simple/complex badge any more; a planning list will be told apart by
/// its budget bar.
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
      return upperCase(w.length >= 2 ? w.substring(0, 2) : w);
    }
    return upperCase(words[0][0] + words[1][0]);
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
      padding: const EdgeInsets.all(AppSpacing.space4),
      child: Row(
        children: [
          if (dragHandle != null) ...[
            dragHandle!,
            const SizedBox(width: AppSpacing.space3),
          ],
          AppListTileIcon(
            monogram: _monogram,
            background: context.colors.accentSoft,
            foreground: context.colors.accentText,
          ),
          const SizedBox(width: AppSpacing.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  list.name,
                  style: context.textStyles.heading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(_subtitle(l10n), style: context.textStyles.caption),
                if (list.budgetMinor != null) ...[
                  const SizedBox(height: AppSpacing.space2),
                  AppBudgetBar(
                    key: const Key('listCardBudgetBar'),
                    budget: list.budgetMinor!,
                    planned: list.plannedTotal,
                    spent: list.spentTotal,
                    currency: currency,
                    compact: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
