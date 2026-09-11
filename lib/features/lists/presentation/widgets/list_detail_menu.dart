import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/shopping_list.dart';
import '../bloc/list_detail_cubit.dart';

/// [ListDetailHeader]'s overflow menu: Rename / Delete list, plus the two
/// confirmation dialogs behind them. Split out of `list_detail_header.dart`
/// to keep that file within its line budget.
class ListDetailMenu extends StatelessWidget {
  const ListDetailMenu({super.key, required this.list});

  final ShoppingList list;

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
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_horiz, color: AppColors.textPrimary),
      onSelected: (String value) {
        if (value == 'rename') unawaited(_rename(context));
        if (value == 'delete') unawaited(_delete(context));
      },
      itemBuilder: (BuildContext _) => [
        PopupMenuItem(value: 'rename', child: Text(l10n.renameList)),
        PopupMenuItem(value: 'delete', child: Text(l10n.deleteList)),
      ],
    );
  }
}
