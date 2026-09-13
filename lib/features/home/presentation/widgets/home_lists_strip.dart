import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_section_header.dart';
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

/// "Active lists" horizontal strip of compact cards, matching
/// `Main.dc.html`. "See all" and each card's tap switch to / push
/// straight onto the Lists tab.
class HomeListsStrip extends StatelessWidget {
  const HomeListsStrip({super.key, required this.lists});

  final List<ShoppingList> lists;

  @override
  Widget build(BuildContext context) {
    if (lists.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppSectionHeader(
          title: l10n.homeActiveLists,
          actionLabel: l10n.seeAll,
          onAction: () => AutoTabsRouter.of(context).setActiveIndex(1),
        ),
        const SizedBox(height: AppSizes.s12),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: lists.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSizes.s12),
            itemBuilder: (BuildContext context, int index) {
              final ShoppingList list = lists[index];
              return SizedBox(
                width: 150,
                child: AppCard(
                  padding: const EdgeInsets.all(AppSizes.s12),
                  onTap: () =>
                      context.router.push(ListDetailRoute(listId: list.id)),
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
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusMd,
                          ),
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
            },
          ),
        ),
      ],
    );
  }
}
