import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_list_tile_icon.dart';
import '../../../lists/domain/entities/shopping_list.dart';
import '../../../../core/util/locale_case.dart';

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
    return upperCase(w.length >= 2 ? w.substring(0, 2) : w);
  }
  return upperCase(words[0][0] + words[1][0]);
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
        padding: const EdgeInsets.all(AppSpacing.space3),
        onTap: () => context.router.push(ListDetailRoute(listId: list.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.space2,
          children: [
            AppListTileIcon(
              monogram: _monogram(list.name),
              background: context.colors.accentSoft,
              foreground: context.colors.accentText,
            ),
            Text(
              list.name,
              style: context.textStyles.heading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(_subtitle(l10n, list), style: context.textStyles.caption),
          ],
        ),
      ),
    );
  }
}
