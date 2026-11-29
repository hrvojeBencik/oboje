import 'package:flutter/material.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/session/solo_scope.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/util/first_name.dart';
import '../../../../core/util/money.dart';
import '../../../../shared/widgets/app_large_title_header.dart';
import '../../domain/entities/shopping_list.dart';
import 'list_detail_menu.dart';

/// The list's large-title header (LargeTitleHeader README): a back link
/// to Lists and the overflow menu (Rename / Delete list, in
/// `list_detail_menu.dart`), then the list name in `display` over a
/// caption with the counts.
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

  String _caption(AppLocalizations l10n, {required bool solo}) {
    if (list.type == ListType.simple) {
      final String base = l10n.itemsLeft(list.openCount);
      if (solo) return base;
      final String? name = partnerName;
      final String shared = name == null || name.isEmpty
          ? l10n.sharedWithPartner
          : l10n.sharedWith(firstName(name));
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
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space4),
      child: AppLargeTitleHeader(
        title: list.name,
        subtitle: _caption(l10n, solo: context.isSolo),
        backLabel: l10n.tabLists,
        actions: [ListDetailMenu(list: list)],
      ),
    );
  }
}
