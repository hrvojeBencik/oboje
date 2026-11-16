import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../shared/widgets/app_section_header.dart';
import '../../../lists/domain/entities/shopping_list.dart';
import 'home_list_strip_card.dart';

/// "Active lists" horizontal strip of compact cards, matching
/// `Main.dc.html`. "See all" and each card's tap switch to / push
/// straight onto the Lists tab. The card itself is
/// `HomeListStripCard` (home_list_strip_card.dart).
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
          style: AppSectionHeaderStyle.heading,
          actionLabel: l10n.seeAll,
          onAction: () => AutoTabsRouter.of(context).setActiveIndex(1),
        ),
        const SizedBox(height: AppSpacing.space3),
        SizedBox(
          height: 128,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: lists.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: AppSpacing.space3),
            itemBuilder: (BuildContext context, int index) =>
                HomeListStripCard(list: lists[index]),
          ),
        ),
      ],
    );
  }
}
