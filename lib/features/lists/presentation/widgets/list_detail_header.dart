import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/db/converters.dart' show ListType;
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_sizes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/util/money.dart';
import '../../domain/entities/shopping_list.dart';
import '../bloc/list_detail_cubit.dart';

/// Back chevron, centered list name, and an overflow menu (Rename /
/// Delete list) over a caption row, matching the header in
/// `ListDetailSimple.dc.html` / `ListDetailComplex.dc.html`.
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
      return name == null || name.isEmpty
          ? base
          : '$base · ${l10n.sharedWith(name)}';
    }
    final int done = list.totalCount - list.openCount;
    final String base = l10n.itemsDone(done, list.totalCount);
    final int estimated = list.estimatedTotal ?? 0;
    return estimated <= 0
        ? base
        : '$base · ${l10n.estimatedSuffix(formatMoney(estimated, currency: currency))}';
  }

  Future<void> _rename(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final TextEditingController controller = TextEditingController(
      text: list.name,
    );
    final String? name = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.renameList),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.renameList),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) unawaited(cubit.rename(name));
  }

  Future<void> _delete(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ListDetailCubit cubit = context.read<ListDetailCubit>();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(l10n.deleteList),
        content: Text(l10n.deleteListConfirm(list.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.deleteList,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await cubit.deleteList();
    if (context.mounted) unawaited(context.router.maybePop());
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
              icon: const Icon(
                Icons.chevron_left,
                color: AppColors.textPrimary,
              ),
            ),
            Expanded(
              child: Text(
                list.name,
                textAlign: TextAlign.center,
                style: AppTextStyles.heading,
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
              onSelected: (String value) {
                if (value == 'rename') unawaited(_rename(context));
                if (value == 'delete') unawaited(_delete(context));
              },
              itemBuilder: (BuildContext _) => [
                PopupMenuItem(value: 'rename', child: Text(l10n.renameList)),
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteList)),
              ],
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.s16),
          child: Text(_caption(l10n), style: AppTextStyles.caption),
        ),
      ],
    );
  }
}
