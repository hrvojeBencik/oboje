import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/shopping_list.dart';
import 'list_detail_menu.dart';

/// Back chevron, centered list name, and an overflow menu (Rename /
/// Delete list, in `list_detail_menu.dart`) over a caption row, matching
/// the header in `ListDetailSimple.dc.html` / `ListDetailComplex.dc.html`.
class ListDetailHeader extends StatelessWidget {
  const ListDetailHeader({
    super.key,
    required this.list,
    required this.currency,
    required this.partnerName,
  });

  final ShoppingList list;
  final String currency;
  final String? partnerName;

  String _caption(AppLocalizations l10n) {
    if (list.type == ListType.simple) {
      final String base = l10n.itemsLeft(list.openCount);
      final String? name = partnerName;
      final String shared = name == null || name.isEmpty
          ? l10n.sharedWithPartner
          : l10n.sharedWith(name);
      return '$base · $shared';
    }
    final int done = list.totalCount - list.openCount;
    final String base = l10n.itemsDone(done, list.totalCount);
    final int estimated = list.estimatedTotal ?? 0;
    return estimated <= 0
        ? base
        : '$base · ${l10n.estimatedSuffix(formatMoney(estimated, currency: currency))}';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => context.router.maybePop(),
              icon: Icon(Icons.chevron_left, color: context.colors.text),
            ),
            Expanded(
              child: Text(
                list.name,
                textAlign: TextAlign.center,
                style: context.textStyles.heading,
              ),
            ),
            ListDetailMenu(list: list),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space4),
          child: Text(_caption(l10n), style: context.textStyles.caption),
        ),
      ],
    );
  }
}
